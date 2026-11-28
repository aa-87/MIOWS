MYAPP ; Minimal independently runnable SSR application.
	DO start^MIO(9080,"REG^MYAPP")
	QUIT
serve
	DO serve^MIO(9080,"REG^MYAPP")
	QUIT
REG(CONF)
	SET CONF("templates","root")="templates/"
	SET CONF("templates","ext")=".html"
	SET CONF("server","templateDir")="templates"
	SET CONF("server","static","enabled")=1
	SET CONF("server","static","mount")="/public"
	SET CONF("server","static","root")="public"
	DO REG^MIOSTATIC(.CONF)
	DO GET^MIO("/","HOME^MYAPP")
	DO GET^MIO("/hello/:name","HELLO^MYAPP")
	DO GET^MIO("/status","STATUS^MYAPP")
	QUIT
HOME(DEV,CONF,REQ,CTX)
	NEW DATA,ERR
	SET DATA("title")="Welcome to MUMPS"
	SET DATA("message")="My first web application"
	DO RENDER^MIO(.DEV,.CONF,.CTX,"home",.DATA,.ERR)
	QUIT
HELLO(DEV,CONF,REQ,CTX)
	NEW DATA,ERR
	SET DATA("title")="Hello "_$$PARAM^MIO(.REQ,"name","World")
	SET DATA("message")="A route parameter passed to MIOTPL."
	DO RENDER^MIO(.DEV,.CONF,.CTX,"home",.DATA,.ERR)
	QUIT
STATUS(DEV,CONF,REQ,CTX)
	NEW DATA
	SET DATA("status")="ok"
	DO JSON^MIO(.DEV,.CONF,.CTX,.DATA)
	QUIT
