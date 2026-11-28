EXSECURET ; Silent-on-success example regression tests.
	NEW CONF,ERR,OK
	SET OK=$$INITX^MIO(.CONF,"REG^EXSECURE",.ERR,9080)
	DO EQ^MIOTASSERT(OK,1,"secure startup")
	DO ROUTE^EXHELP("GET","/private/profile","PROFILE^EXSECURE")
	DO ROUTE^EXHELP("GET","/private/admin","ADMIN^EXSECURE")
	NEW META,V,A
	DO GETMETA^MIOROUTE("GET","/private/admin",.META)
	DO EQ^MIOTASSERT($GET(META("authRequired")),1,"protected route")
	DO EQ^MIOTASSERT($GET(META("roles")),"admin","role required")
	KILL CONF("auth","apiKey")
	SET V="viewer-012345678901234567890123456789",A="admin-012345678901234567890123456789"
	DO KEYS^EXSECURE(.CONF,V,A)
	DO EQ^MIOTASSERT($GET(CONF("auth","apiKey","roles",V,"viewer")),1,"viewer role")
	DO EQ^MIOTASSERT($GET(CONF("auth","apiKey","roles",A,"admin")),1,"admin role")
	DO NOTHAS^MIOTASSERT($NA(CONF("auth","apiKey","roles",V,"admin")),"no escalation")
	KILL CONF("auth","apiKey")
	DO KEYS^EXSECURE(.CONF,V,V)
	DO NOTHAS^MIOTASSERT($NA(CONF("auth","apiKey","allow")),"identical keys denied")
	QUIT
