MYAPPT ; Starter registration and context smoke tests.
	NEW CONF,ERR,OK,P,H,R
	SET OK=$$INITX^MIO(.CONF,"REG^MYAPP",.ERR,9080)
	DO EQ^MIOTASSERT(OK,1,"starter initializes")
	SET OK=$$MATCH^MIOROUTE("GET","/hello/MUMPS",.P,.H,.R)
	DO EQ^MIOTASSERT(OK,1,"starter parameter route")
	DO EQ^MIOTASSERT(H,"HELLO^MYAPP","starter handler")
	DO EQ^MIOTASSERT($GET(P("name")),"MUMPS","starter name")
	DO EQ^MIOTASSERT($GET(CONF("server","static","enabled")),1,"starter assets enabled")
	QUIT
