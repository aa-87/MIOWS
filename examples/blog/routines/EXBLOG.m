EXBLOG ; MIOWS educational example. Run in a disposable environment.
	DO start^MIO(9080,"REG^EXBLOG")
	QUIT
serve(PORT)
	DO serve^MIO($GET(PORT,9080),"REG^EXBLOG")
	QUIT
	;
REG(CONF)
	DO WEB^EXHELP(.CONF)
	DO GET^MIO("/","HOME^EXBLOG")
	DO GET^MIO("/posts/:id","POST^EXBLOG")
	QUIT
POSTS(DATA)
	KILL DATA
	SET DATA("posts",1,"id")=1,DATA("posts",1,"title")="MUMPS on the web"
	SET DATA("posts",1,"summary")="Native routines, familiar globals, modern interfaces."
	SET DATA("posts",2,"id")=2,DATA("posts",2,"title")="Templates and business logic"
	SET DATA("posts",2,"summary")="Separate presentation from data with Mustache."
	QUIT
HOME(DEV,CONF,REQ,CTX)
	NEW DATA,ERR
	DO POSTS(.DATA)
	DO RENDER^MIO(.DEV,.CONF,.CTX,"index",.DATA,.ERR)
	QUIT
POST(DEV,CONF,REQ,CTX)
	NEW DATA,ERR,ID,POSTS
	SET ID=$$PARAM^MIO(.REQ,"id")
	DO POSTS(.POSTS)
	IF '$$IDOK^EXHELP(ID) DO TEXT^MIO(.DEV,.CONF,.CTX,"Not found",404) QUIT
	IF '$DATA(POSTS("posts",ID)) DO TEXT^MIO(.DEV,.CONF,.CTX,"Not found",404) QUIT
	MERGE DATA=POSTS("posts",ID)
	DO RENDER^MIO(.DEV,.CONF,.CTX,"post",.DATA,.ERR)
	QUIT
