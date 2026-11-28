MIOSTARTT ; Native startup and registration regression tests
	NEW CONF,ERR,OK
	DO BOOTCONF^MIO(.CONF)
	DO EQ^MIOTASSERT(CONF("server","listen","port"),9080,"default port")
	DO EQ^MIOTASSERT(CONF("templates","root"),"templates/","native template root")
	DO EQ^MIOTASSERT(CONF("server","static","enabled"),0,"static opt-in")
	SET OK=$$INITX^MIO(.CONF,"",.ERR,70000)
	DO EQ^MIOTASSERT(OK,0,"invalid port rejected")
	SET OK=$$INITX^MIO(.CONF,"",.ERR,9081)
	DO EQ^MIOTASSERT(OK,1,"native startup without JSON")
	DO EQ^MIOTASSERT($GET(^MIO("CONF","server","listen","port")),9081,"effective port published")
	DO EQ^MIOTASSERT($GET(^MIO("ROUTE","RAW","GET","/")),"HOME^MIO","home route")
	DO EQ^MIOTASSERT($GET(^MIO("ROUTE","RAW","GET","/healthz")),"HEALTH^MIOHEALTH","health route")
	DO NOTHAS^MIOTASSERT($NAME(^MIO("ROUTE","RAW","GET","/metrics")),"metrics opt-in")
	DO NOTHAS^MIOTASSERT($NAME(^MIO("ROUTE","RAW","GET","/bench")),"no benchmark route")
	DO NOTHAS^MIOTASSERT($NAME(^MIO("ROUTE","RAW","WS","/ws")),"echo opt-in")
	SET OK=$$INITX^MIO(.CONF,"EXTRA^MIOSTARTT",.ERR)
	DO EQ^MIOTASSERT(OK,1,"optional application registration")
	DO EQ^MIOTASSERT($GET(^MIO("ROUTE","RAW","GET","/extra")),"HOME^MIO","legacy hook")
	QUIT
	;
EXTRA(CONF)
	DO ADD^MIOROUTE("GET","/extra","HOME^MIO")
	QUIT
