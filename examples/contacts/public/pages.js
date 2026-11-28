'use strict';for(const link of document.querySelectorAll('[data-page]')){const url=new URL(location.href);url.searchParams.set('page',link.dataset.page);link.href=url.pathname+url.search;}
