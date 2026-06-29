<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyUsers/inc/UtentePDCLayout_inc.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<%
If tipoutente<TipoUtenteNews Then
	Response.Redirect "/easyUsers/UtentePdc.asp"
End If 

ModuloID = 5

Dim TitoloNews
Dim Foto, Fotom
Dim arrFoto, TotFoto
Dim FotoGruppo, FotoList
Dim FotoID, Titolo, Didascalia,FotoPosInit
Dim SQL, rs
Dim SQL2, rs2
Dim bg
Dim i, y

Dim FotoZoomW, FotoZoomH, FotoZoom
Dim FotoVisibile
Dim ContaCampi
Dim conta
Dim ParamBack
Dim gruppo_i
Dim PageGallery

ReDim titolo(LangMax)
ReDim didascalia(LangMax)

PageID = Request("PageID")
If PageID="" Then PageID = Request("ID")
ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(Request.QueryString, "FotoID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'la funzione restituisce il ? iniziale
BackPage = "/easyPages/PagesElenco.asp?" & ParamBack

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
Set rs2 = Server.CreateObject("ADODB.Recordset")
''***ricrea numerazione (quando serve)
i = 0
FotoList =0
SQL = "SELECT FotoExtraID FROM FotoExtra WHERE PageID=" & PageID
SQL  = SQL & " ORDER BY  FotoList, Foto"
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
Do While Not rs.EOF
	i = i + 1
	If i=cint(FotoList) Then i=i+1
	SQL2 = "UPDATE FotoExtra SET FotoList=" &  i
	SQL2 = SQL2 & " WHERE FotoExtraID=" & rs("FotoExtraID")
	rs2.Open SQL2, connection
	rs.Movenext
Loop
SET rs2 = Nothing
rs.close


'*** Estrae dati
fotom = ""
foto = ""
i = 1
SQL = "SELECT FotoExtraID, Foto, FotoList, FotoPosInit, Pages.Titolo" & LangAreaPred
SQL = SQL & ", FotoW, FotoH, FotoZoom, FotoZoomW, FotoZoomH, FotoVisibile, FotoGruppo, Pages.PageGallery"
For i = 1 to LangMax
	If eval("lang"& i)= True Then
		SQL = SQL & " , FotoExtra.FotoT_"& l(i) &", FotoExtra.FotoD_"& l(i)
	End If
Next
SQL = SQL & " FROM FotoExtra RIGHT JOIN Pages ON FotoExtra.PageID=Pages.PageID"
If LangPred>1 Then
	SQL = SQL & " LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID"
End If
SQL = SQL & " WHERE Pages.PageID=" & PageID
SQL  = SQL & " ORDER BY FotoGruppo, FotoList" 
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If not rs.EOF Then
	arrFoto = rs.GetRows()
	TotFoto = cint(UBOUND(arrFoto,2))
	TitoloNews = arrFoto(4,0)
	If TotFoto=0 AND ISNull(arrFoto(0,0))  Then TotFoto = -1 
	PageGallery = arrFoto(12,0)
End If
rs.close
SET rs = Nothing

If (PageGallery=""  OR IsNull(PageGallery) OR PageGallery=0) AND PageGalleryPred<>PageGallery Then 
	PageGallery=PageGalleryPred
End If

TitoloPagina = "Inserimento foto: " & TitoloNews
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- InstanceBeginEditable name="head" --><!-- InstanceEndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="page-cont">
            
   <% If TipoUtente=100 Then %>
    <form action="/easyPages/foto/ModelloGalleryAgg.asp" method="post" name="ModificaGallery" id="ModificaGallery">
     <table width="99%" class="table table-sfondo" border="0" cellspacing="2" cellpadding="5" align="center">
        <tr>
        <td align="left" ><h2>Attiva gallery e scegli la tipologia:</h2></td>
          <td align="left" >
          <select size="1" name="PageGallery" id="PageGallery">
                  <option value="0" <%= selected(0, PageGallery) %>>No Gallery</option> 
                  <option value="1" <%= selected(1, PageGallery) %>>Flash</option>
                  <option value="2" <%= selected(2, PageGallery) %>>Icone e Foto Grande con Zoom Shadowbox</option>
                  <option value="7" <%= selected(7, PageGallery) %>>Icone e Zoom Shadowbox </option>
                  <option value="8" <%= selected(8, PageGallery) %>>Foto grande e Zoom Shadowbox</option>
                  <option value="9" <%= selected(9, PageGallery) %>>Carosello di icone e Zoom Shadowbox</option>
                  <option value="3" <%= selected(3, PageGallery) %>>Javascript scorrevole</option>
                  <option value="4" <%= selected(4, PageGallery) %>>Effetto dissolvenza con pager</option>
                  <option value="5" <%= selected(5, PageGallery) %>>Effetto dissolvenza senza pager</option>
                  <option value="6" <%= selected(6, PageGallery) %>>Effetto dissolvenza avanti/ indietro</option>
                </select>
            &nbsp;&nbsp;&nbsp;&nbsp; &nbsp;&nbsp;  
            <input name="PageID" type="hidden" id="PageID" value="<%= PageID %>" />
       		<input name="ParamBack" type="hidden" id="ParamBack" value="<%= ParamBack %>" />
            <button type="submit" class="btn btn-primary"><%= BtnSubmit %></button>            </td>
        </tr>
      </table>
   </form>   
  <% End If %> 
   <p>&nbsp;&nbsp;</p>
    <div class="testo">Puoi completare la scheda con <strong><%= CnfFotoExtraTot %></strong> immagini aggiuntive. Le immagini saranno visualizzate seconto il layout selezionato (animato o statico).<br />
Per<strong> contare il numero dei caratteri inseriti</strong> nei campi di testo clicca su [<span class="info"> CONTA </span>]. <br /><%= msgHelpHover %>
        <% If TipoUtente=100 Then %>
        <br />
        Dimensioni slide foto: <strong>W: <%= NewsSlideStageW %> - H: <%= NewsSlideStageH %></strong>
        <% End If %>
        </p>
    </div>
    
   <% If TotFoto<CnfFotoExtraTot-1 Then 
		FotoPosInit=NewsSlideScrollPred 
		FotoList = TotFoto+2	'***ATTENZIONE! L'array parte da 0, quindi la nuova foto partirà da +2	%>
    <h3>Invia nuova immagine</h3>
    <form action="UserFotoAgg.asp" method="post" enctype="multipart/form-data" name="NuovaFoto" id="NuovaFoto">
      <table  width="99%" class="table table-sfondo" border="0" cellspacing="1" cellpadding="1" align="center">
        <tr>
          <td ><div class="label">Invia File</div></td>
          <td width="30" ><%= FncIconRequired%></td>
          <td width="30" >&nbsp;</td>
          <td ><input name="foto" type="file" id="foto" size="50" /></td>
          <td width="32"><%= FncIconHelp("Il nome del file può contenere solo: <strong>lettere, numeri e i segni di trattino o sottolineatura</strong>; non è consentita nessuna punteggiatura ad eccezione del punto che precede l'estensione") %></td>
          <td width="200"  class="info">&nbsp;</td>
        </tr>
        <% If AdvUploadFoto = True AND TipoUtente=100 Then %>
        <tr>
          <td ><div class="label">Origine File <br />
            (solo aldersoft) </div></td>
          <td width="30" >&nbsp;</td>
          <td width="30" >&nbsp;</td>
          <td   ><table width="100%" border="0" cellspacing="0" cellpadding="1">
              <tr>
                <td class="piccolo"></td>
                <td><input name="FotoNome" type="text" id="FotoNome" size="40" />
                  <font color="FFFF99"> .jpg</font></td>
              </tr>
              <tr>
                <td class="piccolo"><font color="FFFF99">URL completa </font></td>
                <td><input name="FotoUrl" type="text" id="FotoUrl" size="40" /></td>
              </tr>
            </table></td>
          <td width="32" align="center"   >&nbsp;</td>
          <td width="200"  class="info" >&nbsp;</td>
        </tr>
        <% End If 'AdvUploadFoto 
		
		If CnfFotoExtraT = True Then 
			For y = 1 to LangMax
				If eval("lang"& y)= True Then %>
                    <tr>
                      <td ><div class="label"><%= EtiTitoloFoto %></div></td>
                      <td width="30" >&nbsp;</td>
                      <td width="30" ><% If ModMultiLingua=True Then %>
                        <img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="21" height="14" alt="<%= ltxt(y) %>" border="0" />
                      <% End If %></td>
                      <td ><input name="titolo<%= y %>" id="titolo<%= y %>" type="text" value="<%= titolo(y) %>" size="50" />&nbsp;[<span class="info"> <a href="#" title="Conta caratteri inseriti" onClick="return CheckLunghezzaTesto('titolo<%= y %>',40)">CONTA</a> </span>]<br />
                      <div id="info_titolo<%= y %>"></div></td>
                      <td width="32" align="center" >&nbsp;</td>
                      <td width="200"  class="info"><% If y=1 Then %>
                        Breve didascalia della foto<br />
                        <em>
                        <% End If %>
                        <%= MaxCharMsg  %> 40</em></td>
                    </tr>
               <% End If 'eval("lang"& y)= True
            Next	'For Lingue
        End If 'CnfFotoExtraT
		 
		If CnfFotoExtraD = True Then 
			 For y = 1 to LangMax
				If eval("lang"& y)= True Then   %>
                    <tr>
                      <td ><div class="label"><%= EtiDescrFoto %></div></td>
                      <td width="30" >&nbsp;</td>
                      <td width="30" ><% If ModMultiLingua=True Then %>
                        <img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="21" height="14" alt="<%= ltxt(y) %>" border="0" />
                        <% End If %></td>
                      <td ><textarea id="Didascalia<%= y %>" name="Didascalia<%= y %>" cols="45" rows="2"><%= Didascalia(y) %></textarea>&nbsp;[<span class="info"> <a href="#" title="Conta caratteri inseriti" onClick="return CheckLunghezzaTesto('titolo<%= y %>',40)">CONTA</a> </span>]<br />
                      <div id="info_Didascalia<%= y %>"></div></td>
                      <td width="32" align="center" >&nbsp;</td>
                      <td width="200"  class="info">Descrizione della foto<br />
                        <em><%= MaxCharMsg  %> 200</em></td>
                    </tr>
            	<% End If 	'eval("lang"& y)= True
             Next		'For Lingue
		End If 'CnfFotoExtraD 
			 
		If CnfFotoExtraSlide=True AND NewsSlideScrollPred<>"0" Then %>
            <tr>
              <td ><div class="label">Movimento<br />
                (scorrimento della foto)</div></td>
              <td width="30"  >&nbsp;</td>
              <td width="30"  >&nbsp;</td>
              <td  ><table width="420" border="1" cellpadding="1" cellspacing="1" bordercolor="#DFDFDF">
                  <% If foto="" OR FotoPosInit="A" Then  %>
                  <tr>
                    <td colspan="2"><input name="FotoPosInit" type="radio" value="A" <%= checked(FotoPosInit,"A") %> />
                      selezione automatica</td>
                    <td bgcolor="#999999">&nbsp;&nbsp;automatico</td>
                  </tr>
                  <% End If %>
                  <% If foto="" OR FotoPosInit="0" Then  %>
                  <tr>
                    <td colspan="2" ><span class="fas fa-arrow-right page-liv1"></span> <span class="fas fa-arrow-left page-liv1"></span>
                      <input name="FotoPosInit" type="radio" value="0" <%= checked(FotoPosInit,"0") %> />
                      inscritta nel layout</td>
                    <td bgcolor="#999999">&nbsp;&nbsp;foto statica</td>
                  </tr>
                  <% End If %>
                  <% If foto="" OR FotoPosInit="R" OR FotoPosInit="L" Then  %>
                  <tr>
                    <td><span class="fas fa-arrow-right page-liv1"></span>
                      <input name="FotoPosInit" type="radio" value="R" <%= checked(FotoPosInit,"R") %> />
                      verso destra</td>
                    <td><span class="fas fa-arrow-left page-liv1"></span>
                      <input name="FotoPosInit" type="radio" value="L" <%= checked(FotoPosInit,"L") %> />
                      verso sinistra</td>
                    <td bgcolor="#999999">&nbsp;&nbsp;scorr. orizzontale </td>
                  </tr>
                  <% End If %>
                  <% If foto="" OR FotoPosInit="T" OR FotoPosInit="B" Then  %>
                  <tr>
                    <td><span class="fas fa-arrow-down page-liv1"></span>
                      <input name="FotoPosInit" type="radio" value="T" <%= checked(FotoPosInit,"T") %> />
                      verso il basso </td>
                    <td><span class="fas fa-arrow-up page-liv1"></span>
                      <input name="FotoPosInit" type="radio" value="B" <%= checked(FotoPosInit,"B") %> />
                      verso l'alto</td>
                    <td bgcolor="#999999">&nbsp;&nbsp;scorr. verticale </td>
                  </tr>
                  <% End If %>
                </table></td>
              <td width="32" align="center"  >&nbsp;</td>
              <td width="200"  class="info">&nbsp;</td>
            </tr>
        <% End If 'CnfFotoExtraSlide %>
        <tr>
          <td colspan="6" align="center" ><input type="hidden" name="PageID" value="<%= PageID %>" />
            <input type="hidden" name="TitoloNews" value="<%= TitoloNews %>" />
            <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
            <input type="hidden" name="PageGallery" value="<%= PageGallery %>" />
            <input type="hidden" name="FotoList" value="<%= FotoList %>" />
            <button type="button" class="btnmedioscuro" onClick="window.location.href='<%= BackPage %>'"><%= BtnBack %></button>
            <button type="submit" class="btn btn-primary"><%= btnSubmit %></button>
              </td>
        </tr>
      </table>
    </form>
<% 
End If 'TotFoto<CnfFotoExtraTot-1

If TotFoto>=0 Then %>
    <h4>Immagini pubblicate:&nbsp; <%= TotFoto+1 %></h4>
    <table width="99%" border="0" align="center" cellpadding="2" cellspacing="1" class="table table-sfondo">
    <tr>
          <th align="center">FotoID</th>
          <% If AttivaNewsGruppiFotoExtra>0 Then %><th align="center" >Gruppo</th><% End If %>
          <th align="center">List</th>
          <th align="center">Zoom</th>
          <th align="center">Foto</th>
          <th align="center">Dati</th>
          <th colspan="3" align="center">Azioni</th>
        </tr>
      <%
For i=0 TO TotFoto
	If i>=CnfFotoExtraTot Then Exit For
	FotoList = i+1
	FotoID = arrFoto(0,i)
	foto = arrFoto(1,i)
	'FotoList = arrFoto(2,i)
	FotoPosInit = arrFoto(3,i)
	FotoW = arrFoto(5,i)
	FotoH = arrFoto(6,i)
	FotoZoom = arrFoto(7,i)
	FotoZoomW = arrFoto(8,i)
	FotoZoomH = arrFoto(9,i)
	FotoVisibile = arrFoto(10,i)
	FotoGruppo = arrFoto(11,i)
	ContaCampi = 12
	For y = 1 to LangMax
		If eval("lang"& y)= True Then
			ContaCampi = ContaCampi + 1
			titolo(y) = arrFoto(ContaCampi,i)
			ContaCampi = ContaCampi + 1
			didascalia(y) = arrFoto(ContaCampi,i)
			'Response.Write(titolo(y) & l(y) & " - " &ContaCampi& " <br />")
		End If
	Next

	If foto="" OR IsNull(foto)  Then
		fotom = NoFoto
	Else
		fotom = replace(foto,".","_m.")
		fotom = eNIcoPerc & fotom
		foto = eNImgPerc & foto
	End If
	'*** sfondo riga
	If (i MOD 2)<> 0 Then ' colore righe alternate
		bg = "bg1"
	Else
		bg = "bg2"
	End If
	If request("FotoID")=cstr(FotoID) Then
		bg = "bg3"
	End If
%>
      <form action="UserFotoAgg.asp" method="post" enctype="multipart/form-data" name="FrmFoto<%= FotoID %>" id="FrmFoto<%= FotoID %>">
        
        <tr >
          <td align="right" class="<%= bg %>"><%= FotoID %></td>
           <% If AttivaNewsGruppiFotoExtra>0 Then %>
              <td align="center"  class="<%= bg %>"><select name="FotoGruppo" id="FotoGruppo">
              <% For gruppo_i=1 to AttivaNewsGruppiFotoExtra%>
                <option value="<%= gruppo_i %>" <%= selected(FotoGruppo,gruppo_i) %>><%= Eval("NomeNewsGruppoFotoExtra"&gruppo_i) %></option>
           	 <% Next %>
         	 </select>
          	 </td>
	  	  <% End If %>
          
          <td align="center" class="<%= bg %>"><input name="FotoList" type="text" id="FotoList" value="<%=FotoList%>" size="2" /></td>
          <td align="center" class="<%= bg %>"><input name="FotoZoom" type="checkbox" id="FotoZoom" value="1" <%= checked(1,FotoZoom) %> disabled="disabled"  /></td>
          <td align="center" class="<%= bg %>">
		  <% If foto<>"" Then %>
           <a href="<%= foto %>" title="Immagine visibile al pubblico" data-bs-toggle="tooltip" data-lightbox="gallery" target="_blank"><img src="<%= fotom %>" border="0" alt="<%= foto %>" title="<%= foto %>"width="100" /></a><br />
            <span class="info"><%= FotoW %>x<%= FotoH %>px
            <% If FotoZoom>0 Then %>
            <br />
            Zoom: <%= FotoZoomW %>x<%= FotoZoomH %>
            <% End If %>
            </span>
            <% Else %>
            <img src="<%= fotom %>" border="0" alt="Nuova Foto" title="Nuova Foto" width="100" />
            <% End If 'foto<>"" %></td>
          <td  class="<%= bg %>"><table width="100%" border="0" cellspacing="1" cellpadding="1">
              <tr>
                <td  class="label">Invia File</td>
                <td >&nbsp;</td>
                <td ><input name="foto" type="file" id="foto" size="45" /></td>
              </tr>
              <% If AdvUploadFoto = True AND TipoUtente=100 Then %>
              <tr>
                <td   class="label">Origine File <br />
                  (solo aldersoft) </td>
                <td align="center"   >&nbsp;</td>
                <td   ><table width="100%" border="0" cellspacing="0" cellpadding="1">
                    <tr>
                      <td class="piccolo"></td>
                      <td><input name="FotoNome" type="text" id="FotoNome" size="40" />
                        <font color="FFFF99"> .jpg</font></td>
                    </tr>
                    <tr>
                      <td class="piccolo"><font color="FFFF99">URL completa </font></td>
                      <td><input name="FotoUrl" type="text" id="FotoUrl" size="40" /></td>
                    </tr>
                  </table></td>
              </tr>
              <% End If 'AdvUploadFoto %>
              <% 
			  If CnfFotoExtraT = True Then 
			  	For y = 1 to LangMax
					If eval("lang"& y)= True Then %>
              <tr>
                <td  class="label"><%= EtiTitoloFoto %>&nbsp;<%= Capitalize(ltxt(y)) %></td>
                <td align="center" ><% If ModMultiLingua=True Then %><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="21" height="14" alt="<%= ltxt(y) %>" border="0" /><% End If %></td>
                <td ><input name="titolo<%= y %>" id="frm<%= FotoID %>titolo<%= y %>" type="text" value="<%= titolo(y) %>" size="50" />&nbsp;[<span class="info"> <a href="#" title="Conta caratteri inseriti" onClick="return CheckLunghezzaTesto('titolo<%= y %>',40)">CONTA</a> </span>]<br />
                <div id="info_frm<%= FotoID %>titolo<%= y %>"></div></td>
              </tr>
              <% 
			  		End If 	'eval("lang"& y)
			 	Next	'For Lingue
			 End If 'CnfFotoExtraT 
			 If CnfFotoExtraD = True Then 
			  	For y = 1 to LangMax
					If eval("lang"& y)= True Then %>
              <tr>
                <td  class="label"><%= EtiDescrFoto %>&nbsp;<%= Capitalize(ltxt(y)) %></td>
                <td align="center" ><% If ModMultiLingua=True Then %><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="21" height="14" alt="<%= ltxt(y) %>" border="0" /><% End If %></td>
                <td ><textarea name="Didascalia<%= y %>" id="frm<%= FotoID %>Didascalia<%= y %>" cols="45" rows="2"><%= Didascalia(y) %></textarea>&nbsp;[<span class="info"> <a href="#" title="Conta caratteri inseriti" onClick="return CheckLunghezzaTesto('titolo<%= y %>',40)">CONTA</a> </span>]<br />
                <div id="info_frm<%= FotoID %>Didascalia<%= y %>"></div></td>
              </tr>
              <% End If	'eval("lang"& y)
			  	Next 'For Lingue
			End If 'CnfFotoExtraD 
			If CnfFotoExtraSlide=True AND NewsSlideScrollPred<>"0" Then %>
              <tr>
                <td  class="label">Movimento<br />
                  (scorrimento della foto)</td>
                <td  >&nbsp;</td>
                <td  ><table width="420" border="1" cellpadding="1" cellspacing="1" bordercolor="#DFDFDF">
                    <% If foto="" OR FotoPosInit="A" Then  %>
                    <tr>
                      <td colspan="2"><input name="FotoPosInit" type="radio" value="A" <%= checked(FotoPosInit,"A") %> />
                        selezione automatica</td>
                      <td bgcolor="#999999">&nbsp;&nbsp;automatico</td>
                    </tr>
                    <% End If %>
                    <% If foto="" OR FotoPosInit="0" Then  %>
                    <tr>
                      <td colspan="2" ><span class="fas fa-arrow-left page-liv1"></span> <span class="fas fa-arrow-right page-liv1"></span>
                        <input name="FotoPosInit" type="radio" value="0" <%= checked(FotoPosInit,"0") %> />
                        inscritta nel layout</td>
                      <td bgcolor="#999999">&nbsp;&nbsp;foto statica</td>
                    </tr>
                    <% End If %>
                    <% If foto="" OR FotoPosInit="R" OR FotoPosInit="L" Then  %>
                    <tr>
                      <td><span class="fas fa-arrow-right page-liv1"></span>
                        <input name="FotoPosInit" type="radio" value="R" <%= checked(FotoPosInit,"R") %> />
                        verso destra</td>
                      <td><span class="fas fa-arrow-left page-liv1"></span>
                        <input name="FotoPosInit" type="radio" value="L" <%= checked(FotoPosInit,"L") %> />
                        verso sinistra</td>
                      <td bgcolor="#999999">&nbsp;&nbsp;scorr. orizzontale </td>
                    </tr>
                    <% End If %>
                    <% If foto="" OR FotoPosInit="T" OR FotoPosInit="B" Then  %>
                    <tr>
                      <td><span class="fas fa-arrow-down page-liv1"></span>
                        <input name="FotoPosInit" type="radio" value="T" <%= checked(FotoPosInit,"T") %> />
                        verso il basso </td>
                      <td><span class="fas fa-arrow-up page-liv1"></span>
                        <input name="FotoPosInit" type="radio" value="B" <%= checked(FotoPosInit,"B") %> />
                        verso l'alto</td>
                      <td bgcolor="#999999">&nbsp;&nbsp;scorr. verticale </td>
                    </tr>
                    <% End If %>
                  </table></td>
              </tr>
              <% End If 'CnfFotoExtraSlide %>
          </table></td>
          <td  class="<%= bg %>"><input type="hidden" name="ModuloID" value="<%= ModuloID %>" />
            <input type="hidden" name="FotoID" value="<%= FotoID %>" />
            <input type="hidden" name="PageID" value="<%= PageID %>" />
            <input type="hidden" name="TitoloNews" value="<%= TitoloNews %>" />
            <input type="hidden" name="PageGallery" value="<%= PageGallery %>" />
            <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
            <input type="hidden" name="FotoAlredyUp" value="<%= arrFoto(1,i) %>" />
            <button class="btn btn-sm btn-warning" type="submit" title="<%= EtiAggiornaRiga %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise fa-lg"></i></button></td>
          <td  class="<%= bg %>">
		  <% If FotoVisibile=1 Then %>
            <a title="<%= etiVisibileON %>" data-bs-toggle="tooltip" href="/easyPages/foto/FotoVisibilita.asp?campo=visibile&amp;valore=False&amp;PageID=<%= PageID %>&amp;FotoList=<%= FotoList %>"><i class="bi bi-eye fa-lg link-dark"></i></a>
            <% Else  %>
            <a title="<%= etiVisibileOFF %>" data-bs-toggle="tooltip" href="/easyPages/foto/FotoVisibilita.asp?campo=visibile&amp;valore=True&amp;PageID=<%= PageID %>&amp;FotoList=<%= FotoList %>"><i class="bi bi-eye-slash fa-lg grigio"></i></a>
            <% End If %></td>
          <td  class="<%= bg %>"><a title="<%= etiCancella %>" data-bs-toggle="tooltip" href="/easyAdmin/media/FotoCanc.asp?pageid=<%= PageID %>&FotoID=<%= FotoID %>&ParamBack=<%= Server.urlEncode(ParamBack) %>"><i class="fas fa-trash-alt fa-lg text-danger"></i></a></td>
        </tr>
      </form>
<% Next %>
</table>
<% End If 'TotFoto %></div>
    <!-- InstanceEndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menuDx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- InstanceBeginEditable name="fullwidth-bottom" --><!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
