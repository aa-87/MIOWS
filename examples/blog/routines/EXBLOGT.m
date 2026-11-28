EXBLOGT ; Silent-on-success example regression tests.
	NEW CONF,ERR,OK
	SET OK=$$INITX^MIO(.CONF,"REG^EXBLOG",.ERR,9080)
	DO EQ^MIOTASSERT(OK,1,"blog startup")
	DO ROUTE^EXHELP("GET","/","HOME^EXBLOG")
	DO ROUTE^EXHELP("GET","/posts/1","POST^EXBLOG")
	NEW DATA,OUT
	DO POSTS^EXBLOG(.DATA)
	DO RENDER^MIOTPL("index",.CONF,.DATA,.OUT,.ERR)
	DO OK^MIOTASSERT('$DATA(ERR),"blog render")
	DO OK^MIOTASSERT(OUT["MUMPS on the web","blog list")
	DO OK^MIOTASSERT(OUT["Templates and business logic","blog second post")
	QUIT
