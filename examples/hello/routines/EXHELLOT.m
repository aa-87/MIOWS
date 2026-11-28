EXHELLOT ; Silent-on-success example regression tests.
	NEW CONF,ERR,OK
	SET OK=$$INITX^MIO(.CONF,"REG^EXHELLO",.ERR,9080)
	DO EQ^MIOTASSERT(OK,1,"hello startup")
	DO ROUTE^EXHELP("GET","/","HOME^EXHELLO")
	DO ROUTE^EXHELP("GET","/hello/World","HELLO^EXHELLO")
	QUIT
