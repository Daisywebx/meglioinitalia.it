<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<% 
If TipoUtente<Redazione Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 3
bcLiv2 = etiGestione & " " & lPagina
TitoloPagina = "Gallery foto"

Dim PortaleID, UploadID
Dim Titolo, Anteprima, AnteprimaIco, Visibile
Dim FormDest
Dim ParamBack
Dim TabSel

TabSel = 7
FormDest = "/easyPortal/ePImmaginiAgg.asp"

PortaleID = FixNumInt(Request("PortaleID"),0)
ParamBack = ParamPagina(Request.QueryString, "PortaleID")
Paramback = ParamPagina(Paramback,"ModuloID")
Paramback = ParamPagina(Paramback,"UploadID")
Paramback = ParamPagina(Paramback,"FotoID")
Paramback = ParamPagina(Paramback,"ID")
Paramback = ParamPagina(Paramback,"FotoGruppoSel")
Paramback = ParamPagina(Paramback,"visibilita")
Paramback = ParamPagina(Paramback,"VediAdmin")

UploadID = PortaleID
ConnectionApri()
PortaleInfo(PortaleID) '''*** Informazioni generali pagina
backpage = ThisPage() & "?PortaleID=" & PortaleID

TitoloPagina = TitoloPagina & ": " & Titolo
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!-- TEMPLATE-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplStart.asp"-->
<link rel="stylesheet" href="/js/dropzone/dropzone.min.css">
<!-- NAV-->
<!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
<div class="tab-content">
  <% If PortaleID=0 or errore>0 Then %>
  <div class="alert alert-warning">
    <p>Nessun PortaleID selezionato o PortaleID non valido: la pagina potrebbe essere stata rimossa.</p>
  </div>
  <% Else %>
  <!--#include virtual="/easyAdmin/upload/DropImgInvia_inc.asp"-->
  <% End If %>
</div>
<!-- TEMPLATE-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-1.asp"-->
<% 
'*** FncForm -> DropZoneHandler(strNomeCampo, strTipoFile, nMaxFile)'
DropZoneHandler "file", "image/*", MaxUpdFile
ConnectionChiudi()
%>
<script>
  $(document).ready(function() {  
 
	// ICONA APERTA / CHIUSA PER COLLAPSE RIGA
	$('[data-bs-toggle="collapse"]').on('click',function(){
	  var objectID = $(this).attr("data-bs-target");
	  var rigaID = $(this).attr("data-bs-rigaID");	
	  var btnClassOpen = "#BtnRow_" + rigaID + " .bi.bi-alt";
	  var btnClassClose = "#BtnRow_" + rigaID + " .bi.bi-plus-lg";				//$("#my_id .my_class")
	  
	  $(objectID).on('shown.bs.collapse', function () {
		 $(btnClassClose).removeClass("bi-plus-lg").addClass("bi-alt");
	  });
	  $(objectID).on('hidden.bs.collapse', function () {
		 $(btnClassOpen).removeClass("bi-alt").addClass("bi-plus-lg");
	  });
	
	}); 

// //Gallery
    loadGallery(true, 'a.thumbnail, a.linkfoto');

    //This function disables buttons when needed
    function disableButtons(counter_max, counter_current){
        $('#show-previous-image, #show-next-image').show();
        if(counter_max == counter_current){
            $('#show-next-image').hide();
        } else if (counter_current == 1){
            $('#show-previous-image').hide();
        }
    }

    /**
     *
     * @param setIDs        Sets IDs when DOM is loaded. If using a PHP counter, set to false.
     * @param setClickAttr  Sets the attribute for the click handler.
     */

    function loadGallery(setIDs, setClickAttr){
        var current_image,
            selector,
            counter = 0;

        $('#show-next-image, #show-previous-image').click(function(){
            if($(this).attr('id') == 'show-previous-image'){
                current_image--;
            } else {
                current_image++;
            }

            selector = $('[data-image-id="' + current_image + '"]');
            updateGallery(selector);
        });

        function updateGallery(selector) {
            var $sel = selector;
            current_image = $sel.data('image-id');
            $('#image-gallery-caption').text($sel.data('caption'));
            $('#image-gallery-title').text($sel.data('title'));
            $('#image-gallery-image').attr('src', $sel.data('image'));
            disableButtons(counter, $sel.data('image-id'));
        }

        if(setIDs == true){
            $('[data-image-id]').each(function(){
                counter++;
                $(this).attr('data-image-id',counter);
            });
        }
        $(setClickAttr).on('click',function(){
            updateGallery($(this));
        });
    }


});
function changeTab(val){
    document.getElementById("DZFotoGruppo").value = val;
}
</script>
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-2.asp"-->