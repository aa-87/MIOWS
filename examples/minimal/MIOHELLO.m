MIOHELLO ; Minimal application example
	QUIT
REG(CONF)
	DO ADD^MIOROUTE("GET","/hello","HELLO^MIOHELLO")
	QUIT
HELLO(DEV,CONF,REQ,CTX)
	NEW OBJ
	SET OBJ("message")="Hello from MIOWS"
	DO RESPJSONX^MIOHTTP(.DEV,.CONF,200,.OBJ,$GET(CTX("request_id")),.CTX)
	SET CTX("status")=200
	QUIT
