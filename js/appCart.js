var Cart = function () {
  var IdDelete = 0;
  var backpage = window.location.href.split('?')[0]; 
  
  function CancellaRiga(inputString) {
	IdDelete = inputString; 
  }
	
  // Modal Confirm - DELETE
  function MdlConfirmApri() {
	$('#MdlCartDelete').on('show.bs.modal', function (event) {
	  var button = $(event.relatedTarget) // Button that triggered the modal
	  var title = button.data('title') // Extract info from data-* attributes
	  var id = button.data('deleteid') // Extract info from data-* attributes
	  var modal = $(this)
	  modal.find('.modal-nomearticolo').text(title)
	  IdDelete = id
	})  
  }
  
   // Modal Confirm - Azione pulsante cancella
  function MdlConfirmCancella() {
    $('#confirm-delete').on('click', function (e) {
	  if (IdDelete > 0) {
		$.ajax(
		 {
			 url: "/easyCommerce/CartCanc.asp",
			 type: "POST",
			 data: {
				 conferma: 1,
				 id: IdDelete
			 },
			 success: function () {
				 //location.reload();
				 window.location.href = backpage;
			  }
		 });
	  }
	  });
  }
	
    return {
        init: function () {
            MdlConfirmApri();
			MdlConfirmCancella();
        },
	  };

}();



