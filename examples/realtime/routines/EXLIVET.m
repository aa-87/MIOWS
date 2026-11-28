EXLIVET ; Silent-on-success example regression tests.
	NEW CONF,ERR,OK
	SET OK=$$INITX^MIO(.CONF,"REG^EXLIVE",.ERR,9080)
	DO EQ^MIOTASSERT(OK,1,"realtime startup")
	DO ROUTE^EXHELP("GET","/","HOME^EXLIVE")
	DO ROUTE^EXHELP("WS","/live","MESSAGE^EXLIVE")
	NEW ROOT,REQ
	SET ROOT=$NA(^TMP($J,"EXLIVE"))
	KILL @ROOT
	DO EQ^MIOTASSERT($$VALUE^EXLIVE(ROOT,"get"),0,"initial counter")
	DO EQ^MIOTASSERT($$VALUE^EXLIVE(ROOT,"increment"),1,"increment")
	DO EQ^MIOTASSERT($$VALUE^EXLIVE(ROOT,"get"),1,"read counter")
	KILL @ROOT
	DO EQ^MIOTASSERT($$LOCAL^EXLIVE(.REQ),0,"missing origin rejected")
	SET REQ("hdr","host")="127.0.0.1:9080",REQ("hdr","origin")="http://127.0.0.1:9080"
	DO EQ^MIOTASSERT($$LOCAL^EXLIVE(.REQ),1,"local origin")
	QUIT
