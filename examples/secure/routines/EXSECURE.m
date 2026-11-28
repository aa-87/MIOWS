EXSECURE ; Educational example; run in a disposable environment.
	DO start^MIO(9080,"REG^EXSECURE")
	QUIT
serve(PORT)
	DO serve^MIO($GET(PORT,9080),"REG^EXSECURE")
	QUIT
	;
REG(CONF)
	NEW META
	SET CONF("auth","enabled")=1,CONF("auth","protectMode")="route"
	SET CONF("auth","mode")="api_key"
	KILL CONF("auth","apiKey")
	SET CONF("auth","apiKey","header")="X-Api-Key"
	DO KEYS(.CONF,$ZTRNLNM("MIO_VIEWER_KEY"),$ZTRNLNM("MIO_ADMIN_KEY"))
	DO GET^MIO("/","HOME^EXSECURE")
	SET META("authRequired")=1
	DO GET^MIO("/private/profile","PROFILE^EXSECURE",.META)
	SET META("roles")="admin"
	DO GET^MIO("/private/admin","ADMIN^EXSECURE",.META)
	QUIT
KEYS(CONF,VIEWER,ADMIN)
	; Empty, short, or identical credentials never grant access.
	IF $LENGTH(VIEWER)<32 SET VIEWER=""
	IF $LENGTH(ADMIN)<32 SET ADMIN=""
	IF VIEWER=ADMIN QUIT
	IF VIEWER'="" SET CONF("auth","apiKey","allow",VIEWER)=1,CONF("auth","apiKey","roles",VIEWER,"viewer")=1
	IF ADMIN'="" SET CONF("auth","apiKey","allow",ADMIN)=1,CONF("auth","apiKey","roles",ADMIN,"admin")=1
	QUIT
HOME(DEV,CONF,REQ,CTX)
	DO TEXT^MIO(.DEV,.CONF,.CTX,"Use X-Api-Key on /private/profile and /private/admin")
	QUIT
PROFILE(DEV,CONF,REQ,CTX)
	NEW OBJ
	SET OBJ("status")="authenticated"
	DO JSON^MIO(.DEV,.CONF,.CTX,.OBJ)
	QUIT
ADMIN(DEV,CONF,REQ,CTX)
	NEW OBJ
	SET OBJ("status")="admin"
	DO JSON^MIO(.DEV,.CONF,.CTX,.OBJ)
	QUIT
