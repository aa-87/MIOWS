MIOAPIT ; Public convenience API regression suite.
	NEW CONF,REQ,CTX,META,ERR,OUT,OK,P,H,R,DEV,PATH,DATA,OBJ,RAW
	DO INIT^MIOROUTE(1)
	DO GET^MIO("/users/:id","HOME^MIO")
	DO POST^MIO("/users","HOME^MIO")
	DO PUT^MIO("/users","HOME^MIO")
	DO PATCH^MIO("/users","HOME^MIO")
	DO DELETE^MIO("/users","HOME^MIO")
	DO HEAD^MIO("/users","HOME^MIO")
	SET META("authRequired")=1,META("wsPersistent")=1
	DO WS^MIO("/socket","WSECHO^MIOWS",.META)
	DO COMPILE^MIOROUTE
	DO EQ^MIOTASSERT($GET(^MIO("ROUTE","COMPILE","ok")),1,"API routes compile")
	SET OK=$$MATCH^MIOROUTE("GET","/users/42",.P,.H,.R)
	DO EQ^MIOTASSERT(OK,1,"GET matches")
	MERGE REQ("params")=P
	DO EQ^MIOTASSERT($$PARAM^MIO(.REQ,"id"),42,"route parameter")
	DO EQ^MIOTASSERT($$PARAM^MIO(.REQ,"missing","fallback"),"fallback","parameter default")
	NEW M FOR M="POST","PUT","PATCH","DELETE","HEAD" DO
	. SET OK=$$MATCH^MIOROUTE(M,"/users",.P,.H,.R)
	. DO EQ^MIOTASSERT(OK,1,M_" matches")
	SET OK=$$MATCH^MIOROUTE("WS","/socket",.P,.H,.R)
	DO EQ^MIOTASSERT(OK,1,"WS matches")
	KILL META DO GETMETA^MIOROUTE("WS","/socket",.META)
	DO EQ^MIOTASSERT($GET(META("authRequired")),1,"route metadata")
	DO EQ^MIOTASSERT($GET(META("wsPersistent")),1,"persistent WS metadata")
	SET REQ("query","q")="hello",REQ("hdr","content-type")="text/plain"
	DO EQ^MIOTASSERT($$QUERY^MIO(.REQ,"q"),"hello","query")
	DO EQ^MIOTASSERT($$HEADER^MIO(.REQ,"Content-Type"),"text/plain","case-insensitive header")
	DO EQ^MIOTASSERT($$HEADER^MIO(.REQ,"missing","none"),"none","header default")
	DO BOOTCONF^MIO(.CONF)
	DO BODYINIT^MIOHTTP(.REQ,.CONF,3)
	DO BODYAPPEND^MIOHTTP(.REQ,.CONF,"abc",.ERR)
	SET OK=$$BODY^MIO(.REQ,.OUT,.ERR)
	DO EQ^MIOTASSERT(OK,1,"scalar body")
	DO EQ^MIOTASSERT(OUT,"abc","scalar body content")
	SET CONF("server","limits","maxBodyScalarBytes")=2
	DO BODYINIT^MIOHTTP(.REQ,.CONF,6)
	DO BODYAPPEND^MIOHTTP(.REQ,.CONF,"abc",.ERR)
	DO BODYAPPEND^MIOHTTP(.REQ,.CONF,"def",.ERR)
	SET OK=$$BODY^MIO(.REQ,.OUT,.ERR,6)
	DO EQ^MIOTASSERT(OK,1,"global-backed body")
	DO EQ^MIOTASSERT(OUT,"abcdef","global body content")
	SET OK=$$BODY^MIO(.REQ,.OUT,.ERR,5)
	DO EQ^MIOTASSERT(OK,0,"body limit")
	DO EQ^MIOTASSERT(OUT,"","no partial body")
	DO EQ^MIOTASSERT($GET(ERR("error")),"body_too_large","body error")
	DO BODYFREE^MIOHTTP(.REQ)
	SET OK=$$BODY^MIO(.REQ,.OUT,.ERR,900001)
	DO EQ^MIOTASSERT(OK,0,"invalid scalar limit")
	DO BOOTCONF^MIO(.CONF)
	SET CONF("templates","root")="tmp/"
	SET PATH="tmp/mioapi-template-"_$J_".html"
	KILL ^MIO("TPL","CACHE",PATH)
	; Simulate stale metadata from the previous cache-only renderer.
	SET ^MIO("TPL","CACHE",PATH,"TOK","meta","pmax")=0
	DO OPENOUT
	USE DEV WRITE "Hello {{name}}"
	CLOSE DEV USE $PRINCIPAL
	SET PATH="tmp/mioapi-"_$J_".out"
	DO OPENOUT
	DO TEXT^MIO(.DEV,.CONF,.CTX,"hello",201)
	DO READOUT
	DO OK^MIOTASSERT(RAW["201","text status")
	DO OK^MIOTASSERT(RAW["hello","text body")
	DO OPENOUT
	DO HTML^MIO(.DEV,.CONF,.CTX,"<b>hello</b>")
	DO READOUT
	DO OK^MIOTASSERT(RAW["text/html","HTML content type")
	DO OK^MIOTASSERT(RAW["<b>hello</b>","HTML body")
	DO OPENOUT
	SET OBJ("message")="hello"
	DO JSON^MIO(.DEV,.CONF,.CTX,.OBJ)
	DO READOUT
	DO OK^MIOTASSERT(RAW["application/json","JSON content type")
	DO OK^MIOTASSERT(RAW["hello","JSON body")
	DO OPENOUT
	DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/next")
	DO READOUT
	DO EQ^MIOTASSERT($GET(CTX("status")),303,"redirect status")
	DO OK^MIOTASSERT(RAW["Location: /next","redirect header")
	DO OPENOUT
	DO REDIRECT^MIO(.DEV,.CONF,.CTX,"//example.com")
	DO READOUT
	DO EQ^MIOTASSERT($GET(CTX("status")),400,"external redirect denied")
	DO OPENOUT
	DO REDIRECT^MIO(.DEV,.CONF,.CTX,"/next"_$CHAR(13,10)_"Injected: yes")
	DO READOUT
	DO EQ^MIOTASSERT($GET(CTX("status")),400,"header injection denied")
	DO OPENOUT
	SET DATA("name")="MUMPS"
	DO RENDER^MIO(.DEV,.CONF,.CTX,"mioapi-template-"_$J,.DATA,.ERR)
	DO READOUT
	DO EQ^MIOTASSERT($DATA(ERR),0,"template rendered")
	DO OK^MIOTASSERT(RAW["Hello MUMPS","render body")
	DO EQ^MIOTASSERT($GET(CTX("status")),200,"cold render status")
	DO HAS^MIOTASSERT($NAME(^MIO("TPL","CACHE","tmp/mioapi-template-"_$J_".html","H")),"cold render compiled cache")
	DO NOTHAS^MIOTASSERT($NAME(^TMP($J,"MIO","RENDER")),"render output cleanup")
	; Reuse the warm cache at exactly the rendered byte length.
	DO OPENOUT
	SET CONF("output","maxString")=11
	DO RENDER^MIO(.DEV,.CONF,.CTX,"mioapi-template-"_$J,.DATA,.ERR)
	DO READOUT
	DO EQ^MIOTASSERT($DATA(ERR),0,"warm render exact limit")
	DO OK^MIOTASSERT(RAW["Hello MUMPS","warm render body")
	DO OPENOUT
	SET CONF("output","maxString")=2
	DO RENDER^MIO(.DEV,.CONF,.CTX,"mioapi-template-"_$J,.DATA,.ERR)
	DO READOUT
	DO EQ^MIOTASSERT($GET(ERR("error")),"template_output_too_large","bounded render")
	DO EQ^MIOTASSERT($GET(CTX("status")),500,"render error response")
	DO OK^MIOTASSERT(RAW'["Hello MUMPS","no partial rendered response")
	DO NOTHAS^MIOTASSERT($NAME(^TMP($J,"MIO","RENDER")),"bounded render cleanup")
	DO OPENOUT
	DO RENDER^MIO(.DEV,.CONF,.CTX,"mioapi-missing-"_$J,.DATA,.ERR)
	DO READOUT
	DO EQ^MIOTASSERT($GET(ERR("code")),"TPL_NOFILE","missing template error")
	DO EQ^MIOTASSERT($GET(CTX("status")),500,"missing template status")
	DO OPENOUT
	DO RENDER^MIO(.DEV,.CONF,.CTX,"../invalid",.DATA,.ERR)
	DO READOUT
	DO EQ^MIOTASSERT($GET(CTX("status")),500,"invalid template response")
	DO OK^MIOTASSERT($DATA(ERR)>0,"template error returned")
	SET PATH="tmp/mioapi-template-"_$J_".html"
	KILL ^MIO("TPL","CACHE",PATH)
	OPEN PATH:(READONLY:CHSET="M"):1 IF $TEST CLOSE PATH:DELETE
	QUIT
	;
OPENOUT
	NEW IO SET IO=$IO
	OPEN PATH:(NEWVERSION:STREAM:NOWRAP:CHSET="M")
	SET DEV=PATH
	USE IO
	KILL CTX
	SET CTX("request_id")="api-test"
	QUIT
READOUT
	CLOSE DEV
	OPEN PATH:(READONLY:STREAM:NOWRAP:CHSET="M")
	USE PATH
	NEW C SET RAW=""
	FOR  READ *C QUIT:$ZEOF  SET RAW=RAW_$CHAR(C)
	CLOSE PATH
	USE $PRINCIPAL
	QUIT
