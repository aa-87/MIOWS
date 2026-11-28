EXCONTACTT ; Silent-on-success example regression tests.
	NEW CONF,ERR,OK
	SET OK=$$INITX^MIO(.CONF,"REG^EXCONTACT",.ERR,9080)
	DO EQ^MIOTASSERT(OK,1,"contacts startup")
	DO ROUTE^EXHELP("GET","/","HOME^EXCONTACT")
	DO ROUTE^EXHELP("GET","/contacts/1","EDIT^EXCONTACT")
	DO ROUTE^EXHELP("POST","/contacts","CREATE^EXCONTACT")
	DO ROUTE^EXHELP("POST","/contacts/1","UPDATE^EXCONTACT")
	DO ROUTE^EXHELP("POST","/contacts/1/delete","DELETE^EXCONTACT")
	NEW REQ
	SET REQ("hdr","host")="127.0.0.1:9080",REQ("hdr","origin")="http://127.0.0.1:9080"
	DO EQ^MIOTASSERT($$LOCAL^EXCONTACT(.REQ),1,"local origin")
	SET REQ("hdr","origin")="http://example.com"
	DO EQ^MIOTASSERT($$LOCAL^EXCONTACT(.REQ),0,"cross origin denied")
	KILL REQ("hdr","origin")
	DO EQ^MIOTASSERT($$LOCAL^EXCONTACT(.REQ),0,"missing origin denied")
	QUIT
