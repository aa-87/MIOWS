MIONETT ; Test-only network listener with explicitly registered routes.
	NEW CONF,ERR,PORT
	SET PORT=$ZTRNLNM("MIO_TEST_PORT")
	IF PORT="" ZHALT 2
	IF '$$INITX^MIO(.CONF,"REG^MIONETT",.ERR,PORT) DO FAIL^MIO(.ERR) ZHALT 2
	DO RUN^MIOD(PORT)
	QUIT
	;
REG(CONF)
	SET CONF("websocket","idleTimeoutSeconds")=3
	SET CONF("test","network")=1
	KILL ^MIO("TEST","NETWORK")
	DO ADDWS^MIOROUTE("/test-ws","WSECHO^MIOWS")
	DO ADDWS^MIOROUTE("/api/test-ws","WSECHO^MIOWS")
	DO ADD^MIOROUTE("GET","/api/private","HOME^MIO")
	DO ADD^MIOROUTE("GET","/render","PAGE^MIONETT")
	QUIT
	;
PAGE(DEV,CONF,REQ,CTX)
	NEW TCTX,OUT,ERR,HEAD,OBJ
	SET TCTX("name")="MUMPS"
	DO RENDERANY^MIOTPL("<h1>Hello {{name}}</h1>",.CONF,.TCTX,.OUT,.ERR)
	IF $DATA(ERR) DO  QUIT
	. SET OBJ("error")="template_failed"
	. DO RESPJSONX^MIOHTTP(.DEV,.CONF,500,.OBJ,$GET(CTX("request_id")),.CTX)
	SET HEAD("Content-Type")="text/html; charset=utf-8"
	DO RESPX^MIOHTTP(.DEV,.CONF,200,.HEAD,OUT,$GET(CTX("request_id")),.CTX)
	QUIT

DIAG ; Only test-owned, sanitized diagnostics are printed.
	IF $DATA(^MIO("TEST","NETWORK")) ZWRITE ^MIO("TEST","NETWORK")
	QUIT
