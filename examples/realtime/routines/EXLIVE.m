EXLIVE ; Educational example; run in a disposable environment.
	DO start^MIO(9080,"REG^EXLIVE")
	QUIT
serve(PORT)
	DO serve^MIO($GET(PORT,9080),"REG^EXLIVE")
	QUIT
	;
REG(CONF)
	NEW META
	DO WEB^EXHELP(.CONF)
	DO GET^MIO("/","HOME^EXLIVE")
	SET META("wsPersistent")=1
	DO WS^MIO("/live", "MESSAGE^EXLIVE",.META)
	QUIT
HOME(DEV,CONF,REQ,CTX)
	NEW DATA,ERR
	SET DATA("title")="Live counter"
	DO RENDER^MIO(.DEV,.CONF,.CTX,"index",.DATA,.ERR)
	QUIT
VALUE(ROOT,ACTION)
	IF ACTION="increment" QUIT $INCREMENT(@ROOT)
	QUIT +$GET(@ROOT)
	;
MESSAGE(DEV,CONF,REQ,CTX)
	NEW ACTION,N,ROOT
	; Browser-only localhost demo; reject untrusted origins on each message.
	IF '$$LOCAL(.REQ) DO SENDCLOSE^MIOWS(.DEV,"Origin denied",1008) SET CTX("stop")=1 QUIT
	IF $GET(CTX("OPC"))'=1 DO SENDCLOSE^MIOWS(.DEV,"Text only",1003) SET CTX("stop")=1 QUIT
	SET ACTION=$GET(CTX("payload"))
	IF ACTION'="get",ACTION'="increment" DO SENDTEXT^MIOWS(.DEV,"Invalid command") QUIT
	SET ROOT=$NA(^MIOEX("LIVE","count")),N=$$VALUE(ROOT,ACTION)
	DO SENDTEXT^MIOWS(.DEV,N)
	SET CTX("ws","keep_open")=1
	QUIT
LOCAL(REQ)
	QUIT ($$HEADER^MIO(.REQ,"Host")="127.0.0.1:9080")&($$HEADER^MIO(.REQ,"Origin")="http://127.0.0.1:9080")
