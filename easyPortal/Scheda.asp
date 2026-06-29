<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--include virtual="/easyUsers/setup/cnfUsers.asp"-->
<!--#include virtual="/easyAdmin/function/fncCategorie.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<% 
ModuloID = 3
TitoloPagina = etiPortaleAzienda
MostraTopSlider = True
MostraTitoloPagina = False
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
'Dim bolMostraGallery   serve??
Dim PageSEO, PageMetaDescr
Dim PageFotoTot
Dim arrRecord, totRecord
Dim POvisibile, POdataPub
Dim SQL, rs, joinSQL, selectSQL, ordinaSQL
Dim SelezioneAttiva, BoxVisibili, MostraPrezzo, strLink
Dim conta, pg
Dim i
Dim LinkMappa
DIm SizeColImages, SizeColDescr
'**
Dim NascondiTitolo
Dim PageExist
Dim AddressMap
Dim strRegioni, arrTmp

PageExist = False

' If RilevaMobile=True Then
' 	LinkMappa = "/easyPortal/AccountMappaSimple.asp"
' Else
' 	LinkMappa = "/easyPortal/AccountMappa.asp"
' End If

PortaleID = FixNumInt(request("PortaleID"),0)
If PortaleID = 0 Then PortaleID = FixNumInt(request("ID"),0)

ConnectionApri()

arrRegioni = CreaArrayRegione("")

Set rs = Server.CreateObject("ADODB.Recordset")

If PortaleID > 0 Then
joinSQL = "Portale LEFT JOIN listprovince ON Portale.POProv=listprovince.Prov"
joinSQL = "(((" & joinSQL & ") LEFT JOIN portalexcategoria ON Portale.PortaleID = portalexcategoria.PortaleID) LEFT JOIN categoria ON portalexcategoria.CategoriaID = Categoria.CategoriaID)"
joinSQL = "( " & joinSQL & " LEFT JOIN Anagrafica ON Portale.AnagraficaID=Anagrafica.AnagraficaID) LEFT JOIN tblrelazioni ON Portale.PortaleID=TblRelazioni.PortaleID"
joinSQL = " FROM " & joinSQL

SQL = "SELECT Portale.*, Anagrafica.Tel1, Anagrafica.Tel2, Anagrafica.Tel3, Anagrafica.Fax, Anagrafica.Email, Anagrafica.Email2, Anagrafica.Txt1, Anagrafica.Txt2, Anagrafica.Txt3, Anagrafica.Bool1, Anagrafica.Bool2, Anagrafica.Bool3, Anagrafica.AccountPayPal, anagrafica.PercentPayPal, Categoria.CategoriaCOD, TblRelazioni.MappaCoordID, RegioneID, RegioneNome" & joinSQL & _
" WHERE Portale.PortaleID = " & PortaleID & " GROUP BY Portale.PortaleID"
rs.Open SQL, Connection
'	Response.Write(SQL)
'	Response.End
If not rs.EOF Then
	PageExist = True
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
	RegioneID = rs("RegioneID")
	RegioneNome = rs("RegioneNome")
	Tel1 = rs("Tel1")
	Tel2 = rs("Tel2")
	Tel3 = rs("Tel3")
	Fax = rs("Fax")
	Email = rs("POEmail1")
	Email2 = rs("POEmail2")
	Txt1 = rs("Txt1")
	Txt2 = rs("Txt2")
	Txt3 = rs("Txt3")
	Bool1 = rs("Bool1")
	Bool2 = rs("Bool2")
	Bool3 = rs("Bool3")
	InserzionistaID = rs("AnagraficaID")
	AddressMap = Trim(PoIndirizzo) & ", " & POcap & " " & POcitta & " " & Prov & " Italia"
	strRegioni = rs("arrRegioni")
	'***SEO
	PageTitolo = POAzienda
	PageSEO = rs("keywords" & LangArea)
	PageMetaDescr = rs("MetaDescr" & LangArea)
	PaginaURLRewrite = rs("POSlug")
	End If
	rs.Close


	If PageSEO="" OR IsNull(PageSEO) Then PageSEO = Session("defaultKeywords")
	If PageMetaDescr="" OR IsNull(PageMetaDescr) Then PageMetaDescr = Session("defaultKeywords")
	If PaginaURLRewrite="" OR IsNull(PaginaURLRewrite) Then PaginaURLRewrite = FixFile(POAzienda)
	TitoloPagina = PageTitolo
Else
	errore = errore + 1
	msgErrore = "Siamo spiacenti: "& lcase(etiPortaleAzienda) &" non trovato"
End If	'PortaleID = 0
Set rs = Nothing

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

If (Immagine <>"" AND Not IsNull(Immagine)) OR PageFotoTot >0 Then
	Immagine = "/easyUp/portal/" & replace(Immagine,"_m.",".")
	'Immagine = "/easyAdmin/upload/ViewImage.asp?crop=0&w=500&h=500&f=" & Immagine
	'*** COLONNA IMMAGINE E DESCRIZIONE
	'SizeColImages = "col-md-4 col-md-push-4 col-sm-4 col-sm-push-4"
	'SizeColDescr = "col-md-8 col-md-pull-8 col-sm-8 col-sm-pull-8"
	SizeColImages = "col-lg-5 col-md-6"
	SizeColDescr = "col-lg-7 col-md-6"
Else
	SizeColImages = "hidden"
	SizeColDescr = "col-md-12"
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
pageMetaTitle = SnippetTitolo
defaultDescription = SnippetTesto
defaultKeywords = SnippetTesto

'''*** Pagina Canonical / reindirizzamento
If PageExist = True Then
	CreaPaginaCanonical(PortaleID)
Else
	IndicizzaMotori = "noindex, nofollow"
End If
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
			<div class="d-block d-sm-none">
				<h2><%= TitoloPagina %></h2>
			</div>
			<% 
			If cdbl(totFotoGruppo(1)) = 0 Then 
				%>
				<div class="slide">
					<img src="<%= immagine %>" class="img-fluid" style="width:100%; height:auto;">
				</div>
				<%
			Else
				GalleryCreaSQL "PortaleID=" & PortaleID, "", PortaleID	'RAND()
				MostraGalleryAlt "slide", PortaleID, 1, 0	
			End If
			%>
        </div>
        <div class="<%= SizeColDescr %> descrizione">
			<div class="d-none d-sm-block">
				<h2><%= TitoloPagina %></h2>
			</div>
			<%= POdescr %>   
		    </div>
        </div><!--//row-->
		<hr class="my-5">
        <div class="row margin-bottom-20">  
	    	<div class="col-md-6 col-sm-6">
            	<h2>Dove siamo</h2>
 				<p class="lead">
					<strong><%= POAzienda %></strong><br>
					<%= PoIndirizzo %>&nbsp; 
					<%= POcap %>&nbsp; <%= POcitta %> &nbsp;
					<% If Prov<>"" Then %>(<%= Prov %>)<br><% End If %>
					<% 
					For i = 1 to 3
						If POtel(i)<>"" Then Response.Write("<br><i class=""bi bi-lg bi-telephone""></i> <a href=""tel:"& POtel(i) &""">" & POtel(i) & "</a> &nbsp;&nbsp;&nbsp;") 
					Next 
					If POfax<>"" Then
						Response.Write("<br><i class=""bi bi-lg bi-telephone-fill""></i> " & POfax )
					End If
					If email<>"" AND TipoUtente=999 Then
						Response.Write("<br><i class=""bi bi-lg bi-envelope""></i> " & Email & "&nbsp;&nbsp;&nbsp;")
					End If
					If email2<>"" AND TipoUtente=999 Then
						Response.Write(Email2)
					End If
					If POurl<>"" Then
						Response.Write("<br><i class=""bi bi-lg bi-link-45deg me-2""></i><a href=""https://"& POurl &""" target=""_blank"" rel=""noopener"">" & POurl & "</a><br>")
					End If
					%>
				</p>
				<% 
				If TipoUtente=100 Then %>
					<h5 class="text-danger">Info Aldersoft</h5>
					
					<% 
					Response.Write( "<div class=""grande text-danger"">" )
					If strRegioni = "" Then
						Response.Write( "Nessuna indicazione" )
					ElseIf strRegioni = "99" Then
						Response.Write( "Tutte" )
					Else
						arrTmp = split(strRegioni,",")
						For i = 0 to UBOUND(arrTmp)
							Response.Write(ScriviRegioneNome(arrTmp(i))  & " " )
							'Response.Write( etiArrayMulti(arrRegioni,arrTmp(i)) & " ")
						Next
					End If
					Response.Write( "<br>" & Email  ) 
					Response.Write( "</div>" )
				End If 
				%>
			</div>
			<div class="col-md-6 col-sm-6">
				<div id="map"></div>
            </div>
          </div> <!--//row-->
          <hr class="mt-5">
          <% 
		  '***** store
		  BoxMostra = "portale"
		  BoxColStile = "col-lg-2 col-sm-3 col-xs-6"
		  %>
          <!--include virtual="/easyStore/BoxEvid_inc.asp"-->
		<% 
		'***** store
		BoxMostra = "regione"
		BoxColStile = "col-sm-3 col-6"
		%>
		<!--#include virtual="/easyPages/BoxEvid_inc.asp"--> 
		<% 
	End If 'errore>0 
	
	If TipoUtente>=Redazione Then
        '*** /// QRCODE 
        Response.Write( "<div class=""text-center"">"  )
        MostraQRCode PaginaCanonical, 150 
        Response.Write(  "</div>" )
	End If
	%>
<div class="container">
	<% call ContaVisite(PortaleID, ModuloID) %>
</div>
<!--#include virtual="/pagine/layout/PageTplEnd1.asp"-->
<!--#include virtual="/easyPortal/inc/SchedaMap_js.asp"-->
<!--#include virtual="/pagine/layout/PageTplEnd2.asp"-->
<% ConnectionChiudi() %>