<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 3
TitoloPagina = etiPortaleAzienda
MostraTopSlider = True
JcarouselAttivo = True

'*** Menu laterali
MenuSxSize = 0
MenuDxSize = 0
ContSize = ContSize + MenuSxSize + MenuDxSize

Dim InserzionistaID, PortaleID
Dim POAzienda, POdescr, POTipo
Dim Immagine
DIm POemail(5), POurl
Dim PoIndirizzo, POcap, POcitta, Prov
Dim POtel(3), POfax
Dim Tel1, Tel2, Tel3, Fax, Email, Email2, Txt1, Txt2, Txt3, Bool1, Bool2, Bool3
Dim bolAcconto, bolAcquisto, bolPagoBancomat
Dim AccountPayPal, PercentPayPal
'Dim PageTitolo, 
Dim PageSEO, PageMetaDescr
Dim PageFotoTot
Dim arrRecord, totRecord
Dim POvisibile, POdataPub
Dim SQL, rs, SelectSQL, OrdinaSQL
Dim SelezioneAttiva, BoxVisibili, MostraPrezzo, strLink
Dim conta, pg
Dim i
Dim LinkMappa
DIm SizeColImages, SizeColDescr
'**
Dim NascondiTitolo


If RilevaMobile=True Then
	LinkMappa = "/easyPortal/AccountMappaSimple.asp"
Else
	LinkMappa = "/easyPortal/AccountMappa.asp"
End If

PortaleID = FixNumInt(request("PortaleID"),0)
If PortaleID = 0 Then PortaleID = FixNumInt(request("ID"),0)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

If PortaleID > 0 Then
	SQL = "SELECT Portale.*, Anagrafica.Tel1, Anagrafica.Tel2, Anagrafica.Tel3, Anagrafica.Fax, Anagrafica.Email, Anagrafica.Email2, Anagrafica.Txt1, Anagrafica.Txt2, Anagrafica.Txt3, Anagrafica.Bool1, Anagrafica.Bool2, Anagrafica.Bool3, Anagrafica.AccountPayPal, anagrafica.PercentPayPal, Categoria.CategoriaCOD, TblRelazioni.MappaCoordID"
	SQL = SQL & " FROM (((Portale LEFT JOIN portalexcategoria ON Portale.PortaleID = portalexcategoria.PortaleID) LEFT JOIN categoria ON portalexcategoria.CategoriaID = Categoria.CategoriaID) LEFT JOIN Anagrafica ON Portale.AnagraficaID=Anagrafica.AnagraficaID) LEFT JOIN tblrelazioni ON Portale.PortaleID=TblRelazioni.PortaleID"
	SQL = SQL & " WHERE Portale.PortaleID = " & PortaleID & " GROUP BY Portale.PortaleID"
	rs.Open SQL, Connection
'	Response.Write(SQL)
'	Response.End
	If not rs.EOF Then
	  POTipo = FixNumInt(rs("POTipo"),1)
	 ' CategoriaCOD = rs("CategoriaCOD")
	  POazienda = rs("POazienda")
	  POdescr = rs("POdescr")
	  POurl = rs("POurl")
	  For i = 1 to 5
		  POemail(i) = rs("POemail"&i)
	  Next
	  PoIndirizzo = rs("PoIndirizzo")
	  POcap = rs("POcap")
	  POcitta = rs("POcitta")
	  Prov = rs("POprov")
	  For i = 1 to 3
		  POtel(i) = rs("POtel"&i)
	  Next
	  POfax = rs("POfax")
	  POvisibile = rs("POvisibile")
	  POdataPub = rs("POdataPub")	
	  Immagine = rs("POFoto1")
	  Tel1 = rs("Tel1")
	  Tel2 = rs("Tel2")
	  Tel3 = rs("Tel3")
	  Fax = rs("Fax")
	  Email = rs("Email")
	  Email2 = rs("Email2")
	  Txt1 = rs("Txt1")
	  Txt2 = rs("Txt2")
	  Txt3 = rs("Txt3")
	  Bool1 = rs("Bool1")
	  Bool2 = rs("Bool2")
	  Bool3 = rs("Bool3")
	  InserzionistaID = rs("AnagraficaID")
	  AccountPayPal = rs("AccountPayPal")
	  PercentPayPal = rs("PercentPayPal")
	  
	  bolAcconto = "NO"
	  If POTipo = 3 Then 
		  bolAcquisto = "SI"
	  Else
		  bolAcquisto = "NO"
	  End If
	  If bolAcquisto = "SI" AND AccountPayPal<>"" Then
		If PercentPayPal>0 Then bolAcconto = "SI"
	  End If
	End If
	
	'***SEO
	PageTitolo = POAzienda
	PageSEO = rs("keywords" & LangArea)
	If PageSEO="" OR IsNull(PageSEO) Then PageSEO = Session("defaultKeywords")
	PageMetaDescr = rs("MetaDescr" & LangArea)
	If PageMetaDescr="" OR IsNull(PageMetaDescr) Then PageMetaDescr = Session("defaultKeywords")
	PaginaURLRewrite = rs("POSlug")
	rs.Close

	TitoloPagina = PageTitolo
Else
	errore = errore + 1
	msgErrore = "Siamo spiacenti: "& lcase(etiPortaleAzienda) &" non trovato"
End If	'PortaleID = 0
Set rs = Nothing

If Immagine<>"" AND Not IsNull(Immagine) Then
	Immagine = "/easyUp/portal/orig/" & replace(Immagine,"_m.",".")
	Immagine = "/easyAdmin/upload/ViewImage.asp?crop=0&w=500&h=500&f=" & Immagine
	'*** COLONNA IMMAGINE E DESCRIZIONE
	'SizeColImages = "col-md-4 col-md-push-4 col-sm-4 col-sm-push-4"
	'SizeColDescr = "col-md-8 col-md-pull-8 col-sm-8 col-sm-pull-8"
	SizeColImages = "col-lg-5 col-md-6"
	SizeColDescr = "col-lg-7 col-md-6"
Else
	SizeColImages = "hidden"
	SizeColDescr = "col-md-12"
End If 

'*** PHOTO GALLERY
'*** dovranno poi essere attivate le librerie js (unificare procedura per moduli)
PageFotoTot = 0
MostraTopSliderPagina = False
ContaFotoxGallery PortaleID, 3
If isArrayEmpty(arrGallery)=False Then
  For i = 0 to UBOUND(arrGallery,2)
	  PageFotoTot = PageFotoTot + cint(arrGallery(0,i))
  Next
End If
If PageFotoTot = 0 Then 
	'bolMostraGallery = False
	Totfoto = -1
Else
	'bolMostraGallery = True
	If PortaleID>0 AND err=0 Then GalleryCreaSQL "PortaleID=" & PortaleID, "", PortaleID	'RAND()
	If NewsSliderGruppiMax>1 Then	'*** Verifico se è attiva la testata (FotoGruppo=2)
		If totFotoGruppo(2)>0 Then 
			MostraTopSliderPagina = True 'mostra slider di pagina (quello generale è controllato da MostraTopSlider)
			MostraTopSlider = False 'nascondo slider generale
			NascondiTitolo = 0
		End If

	End If
End If

'*** Metatag
CreaSnippet 3, PortaleID
defaultTitle = SnippetTitolo
defaultDescription = SnippetTesto
defaultKeywords = SnippetTesto

CreaPaginaCanonical(PortaleID)


%>
<!--#include virtual="/pagine/layout/PageTplStart.asp"-->

<%
'PageExist = True 
If MostraTopSliderPagina = True Then   'Mostra slider di pagina
	'***Intestazione
	GalleryCover(2)
	'MostraGalleryAlt "slidetop", PortaleID, 2, 0		'5: dissolvenza + dots; 0: Parallax (s con 1 immagine)
	If MostraTopSlider = False AND cnfTitolohover = True AND NascondiTitolo = 0 Then 'verifica visibilità slider generale
		For i=0 to totGallery
		  If arrGallery(1,i) = 2 Then		'FotoGruppo
			If arrGallery(0,i)>"0" Then TitoloPaginaClass = " class=""titolohover""" 'Conteggio immagini
			Exit For
		  End If
		Next
		Response.Write("<div class="""& cnfStileGriglia &""">")
		TitoloPaginaMostra()
		Response.Write("</div>")
		MostraTitoloPagina = False
	End If
End If
%>
<div class="<%= cnfStileGriglia %>">
<%
	If errore>0 Then 
		Response.Write("<p class=""evidenza text-center"">" & msgErrore & "</p>")
    Else 
		 %>
          <div class="row margin-bottom-20">
            <div class="<%= SizeColImages %>">
			<% If totFotoGruppo(1)=0 Then %>
              <img src="<%= immagine %>" class="img-fluid">
			<%
			Else
				GalleryCreaSQL "PortaleID=" & PortaleID, "", PortaleID	'RAND()
				MostraGalleryAlt "slide", PortaleID, 1, 0	
			End If
			   %>
            </div>
            <div class="<%= SizeColDescr %> descrizione"><%= POdescr %>
               
            <div class="aziendadati" style="margin:30px 0">
            <hr>
            <p><strong><%= POAzienda %></strong><br>
            <%= PoIndirizzo %><br>
            <%= POcap %>&nbsp; <%= POcitta %> &nbsp;<% If Prov<>"" Then %>(<%= Prov %>)<% End If %>

            <% 
			For i = 1 to 3
             If POtel(i)<>"" Then Response.Write("<br>Telefono: <strong><a href=""tel:"& POtel(i) &""">" & POtel(i) & "</a></strong> &nbsp;&nbsp;&nbsp;") 
	        Next 
			If POfax<>"" Then
            	Response.Write("<br>Fax: " & POfax )
			End If
			If email<>"" Then
            	Response.Write("<br>Email: " & Email & "&nbsp;&nbsp;&nbsp;")
			End If
			If email2<>"" Then
            	Response.Write(Email2)
			End If
			If POurl<>"" Then
            	Response.Write("<br><strong><a href=""https://"& POurl &""" target=""_blank"">" & POurl & "</a></strong><br>")
			End If
			%>
            </p>
            <hr>
            </div>

            
             </div>
          </div>
          <!--//row-->
          
          <% If TipoUtente=100  Then %>
          
          VEDI MAPPA<br>

          
          CONTATTI<br>

          
          VISTI RECENTEMENTE / CORRELATI<br>

          
          
          <% End If %>

          <div class="dati_azienda row mb-3">
          
            <p><em>Clicca sull'indirizzo per vedere il percorso su mappa</em></p>
          </div>
   
      <div class="col-md-6 col-sm-6">
            <h2>Recapiti</h2>
            <ul class="list-unstyled">
              <% If Tel1<>"" Then %>
              <li>Tel: <a href="tel:<%= Tel1 %>"><%= Tel1 %></a></li>
              <% End If %>
              <% If Tel2<>"" Then %>
              <li>Tel.: <a href="tel:<%= Tel2 %>"><%= Tel2 %></a></li>
              <% End If %>
              <% If Tel1<>""  Then %>
              <li>WHATSAPP: <a href="https://wa.me/<%= st_Whatsapp %>?text=<%= Server.urlEncode("Ho visto il tuo sito e volevo contattarti") %>" class="whatsapp_link"><i class="fa fa-lg fa-whatsapp" aria-hidden="true"></i> + <%= Tel1 %></a> </li>
              <% End If %>
              <% If Email<>"" Then %>
              <li>Email: <a href="mailto:<%= Email %>"><%= Email %></a></li>
              <% End If %>
              <% If Email2<>"" Then %>
              <li>Email: <a href="mailto:<%= Email2 %>"><%= Email2 %></a></li>
              <% End If %>
            </ul>
          </div>
          <div class="col-md-6 col-sm-6">
           &nbsp;
            </div>
          </div>
          <!--//row-->
          <div class="clear"></div>
          <% 
		  BoxMostra = "portale"
		  BoxColStile = "col-lg-2 col-sm-3 col-xs-6"
		  %>
          <!--#include virtual="/easyStore/BoxEvid_inc.asp"-->
          <% End If 'errore>0 %>
<!--#include virtual="/pagine/layout/PageTplEnd1.asp"-->
<!--#include virtual="/pagine/layout/PageTplEnd2.asp"-->
<% ConnectionChiudi() %>