var App = function () {
    function handleBootstrap() {
        /*Bootstrap Carousel*/
//        jQuery('.carousel').carousel({
//            interval: 15000,
//            pause: 'hover'
//        });

		/* Aldersoft*/
		$('[data-toggle="tooltip"]').tooltip({html: true})
//	 	$( "#tabs" ).tabs();
//	 	$( "#accordion" ).accordion({
//		  active: false,
//		  heightStyle: "content",
//		  collapsible: true
//		});
    }
	
	
	//Header fixed (si riduce allo scroll)
    function handleHeader() {
         jQuery(window).scroll(function() {
            if (jQuery(window).scrollTop()>100){
                jQuery(".header-sticky").addClass("header-fixed-shrink");
				//jQuery('#header-logo').attr('src','/Pagine/Sfondi/LogoTop2.png');
            }
            else {
                jQuery(".header-sticky").removeClass("header-fixed-shrink");
				//jQuery('#header-logo').attr('src','/Pagine/Sfondi/LogoTop.png');
            }
        });
    }
	
	//Mega-Menu: limita la propagazione dell'azione al menu interessato
    function handleMegaMenu() {
        $(document).on('click', '.mega-menu .dropdown-menu', function(e) {
            e.stopPropagation()
        })
    }
   
    // Search Box (Menu Header)
    function handleSearch() {
	  $('.search').on("click", function () {
	  if(jQuery('.search-btn').hasClass('fa-search')){
		  jQuery('.search-open').fadeIn(500);
		  jQuery('.search-btn').removeClass('fa-search');
		  jQuery('.search-btn').addClass('fa-times');
	  } else {
		  jQuery('.search-open').fadeOut(500);
		  jQuery('.search-btn').addClass('fa-search');
		  jQuery('.search-btn').removeClass('fa-times');
	  }
  	 });
	}


    return {
        init: function () {
            handleBootstrap();
			handleSearch();
            handleHeader(); 
            //handleMegaMenu();
			//handleSmoothAnchorage()
        },

	  };

}();