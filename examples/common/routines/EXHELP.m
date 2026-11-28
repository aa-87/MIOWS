EXHELP ; Shared example-only helpers, not part of the MIOWS runtime.
	QUIT
	;
WEB(CONF)
	SET CONF("templates","root")="templates/",CONF("templates","ext")=".html"
	SET CONF("server","templateDir")="templates"
	SET CONF("server","static","enabled")=1,CONF("server","static","mount")="/public"
	SET CONF("server","static","root")="public"
	DO REG^MIOSTATIC(.CONF)
	QUIT
	;
ROUTE(METHOD,PATH,HANDLER)
	NEW P,H,R,OK
	SET OK=$$MATCH^MIOROUTE(METHOD,PATH,.P,.H,.R)
	DO EQ^MIOTASSERT(OK,1,"match "_METHOD_" "_PATH)
	DO EQ^MIOTASSERT(H,HANDLER,"handler "_METHOD_" "_PATH)
	QUIT
	;
VALID(X,MAX)
	IF $ZLENGTH($GET(X))>MAX QUIT 0
	IF $GET(X)?.E1C.E QUIT 0
	; MIOTPL treats values starting with two dollar signs as callable.
	IF $GET(X)["$" QUIT 0
	QUIT 1
	;
FORM(REQ,DATA,ERR)
	NEW RAW,CT,KEY
	KILL DATA,ERR
	SET CT=$$LOW^MIOHTTP($$HEADER^MIO(.REQ,"Content-Type"))
	IF $PIECE(CT,";")'="application/x-www-form-urlencoded" SET ERR("error")="unsupported_content_type" QUIT 0
	IF '$$BODY^MIO(.REQ,.RAW,.ERR,4096) QUIT 0
	DO DECODEFORM^MIOFNC(RAW,.DATA)
	SET KEY="" FOR  SET KEY=$ORDER(DATA(KEY)) QUIT:KEY=""  DO
	. IF (KEY'="name")&(KEY'="value") SET ERR("error")="unknown_field" QUIT
	. IF $DATA(DATA(KEY))>1 SET ERR("error")="duplicate_field"
	IF $DATA(ERR) QUIT 0
	IF '$$VALID($GET(DATA("name")),80)!($GET(DATA("name"))="") SET ERR("error")="invalid_name" QUIT 0
	IF '$$VALID($GET(DATA("value")),160) SET ERR("error")="invalid_value" QUIT 0
	QUIT 1
	;
IDOK(ID)
	IF $GET(ID)'?1.N QUIT 0
	IF ID<1!(ID>100) QUIT 0
	QUIT ID=+ID
	;
SAVE(ROOT,ID,NAME,VALUE,ERR)
	NEW N
	KILL ERR
	IF '$$VALID($GET(NAME),80)!($GET(NAME)="") SET ERR("error")="invalid_name" QUIT 0
	IF '$$VALID($GET(VALUE),160) SET ERR("error")="invalid_value" QUIT 0
	IF $GET(ID)'="",'$$IDOK(ID) SET ERR("error")="invalid_id" QUIT 0
	LOCK +@ROOT:2
	IF '$TEST SET ERR("error")="busy" QUIT 0
	IF $GET(ID)="" DO
	. SET N=+$GET(@ROOT@("next"))+1
	. IF N>100 SET ERR("error")="demo_limit" QUIT
	. SET @ROOT@("next")=N
	ELSE  DO
	. SET N=ID
	. IF '$DATA(@ROOT@("row",N)) SET ERR("error")="not_found"
	IF $DATA(ERR) LOCK -@ROOT QUIT 0
	SET @ROOT@("row",N)=NAME_$CHAR(31)_$GET(VALUE)
	LOCK -@ROOT
	QUIT N
	;
REMOVE(ROOT,ID,ERR)
	KILL ERR
	IF '$$IDOK(ID) SET ERR("error")="invalid_id" QUIT 0
	LOCK +@ROOT:2
	IF '$TEST SET ERR("error")="busy" QUIT 0
	IF '$DATA(@ROOT@("row",ID)) LOCK -@ROOT SET ERR("error")="not_found" QUIT 0
	KILL @ROOT@("row",ID)
	LOCK -@ROOT
	QUIT 1
	;
READ(ROOT,ID,OBJ)
	NEW ROW
	KILL OBJ
	IF '$$IDOK(ID) QUIT 0
	SET ROW=$GET(@ROOT@("row",ID))
	IF ROW="" QUIT 0
	SET OBJ("id")=ID,OBJ("name")=$PIECE(ROW,$CHAR(31)),OBJ("value")=$PIECE(ROW,$CHAR(31),2)
	QUIT 1
	;
LIST(ROOT,Q,OBJ)
	NEW ID,N,ROW
	KILL OBJ SET ID=0,N=0
	FOR  SET ID=$ORDER(@ROOT@("row",ID)) QUIT:ID=""  DO
	. KILL ROW
	. IF '$$READ(ROOT,ID,.ROW) QUIT
	. IF $GET(Q)'="",$ZCONVERT(ROW("name"),"L")'[$ZCONVERT(Q,"L") QUIT
	. SET N=N+1 MERGE OBJ("items",N)=ROW
	SET OBJ("count")=N
	QUIT
	;
ERROR(DEV,CONF,CTX,ERR)
	NEW STATUS,CODE,OBJ
	SET CODE=$GET(ERR("error"),"invalid_request"),STATUS=400
	IF CODE="not_found" SET STATUS=404
	IF CODE="body_too_large" SET STATUS=413
	IF CODE="unsupported_content_type" SET STATUS=415
	IF CODE="busy" SET STATUS=503
	IF CODE="demo_limit" SET STATUS=409
	SET OBJ("error")=CODE
	DO JSON^MIO(.DEV,.CONF,.CTX,.OBJ,STATUS)
	QUIT
