<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<Redazione Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 1
bcliv2 = "Slider in Home Page"
TitoloPagina = "Elenco Foto"
FrmAttivaLibrerie = True

Dim BannerID, BannerNome, BannerTipo
Dim Foto, FotoOriginal
Dim arrFoto, TotFoto
Dim FotoID, FotoList
Dim Titolo, Didascalia, FotoSubT, CallToAction 
Dim FotoExtraLink, FotoExtraLinkTarget
Dim FotoVideoLink
Dim FotoClassSpecial, FotoClass1, FotoClass2, FotoClass3
Dim SQL, rs
Dim SQL2
Dim bg, i, y
Dim CropSize
Dim FotoVisibile
Dim ContaCampi, conta
Dim ParamBack
Dim bolEsisteBanner
Dim FotoVisibilita, next_visibilita
Dim Tabsel

ReDim titolo(LangMax)
ReDim didascalia(LangMax)
ReDim FotoSubT(LangMax)
ReDim CallToAction(LangMax)
ReDim FotoVisibilita(LangMax)

TabSel = 4
next_visibilita = 0

BannerID = Request("BannerID")
If BannerID="" Then BannerID = Request("ID")

ParamBack = Request.QueryString
ParamBack = ParamPagina(ParamBack, "BannerID")
ParamBack = ParamPagina(ParamBack, "FotoID")
ParamBack = ParamPagina(ParamBack, "PageID")
ParamBack = ParamPagina(ParamBack, "campo")
ParamBack = ParamPagina(ParamBack, "valore")

BackPage = "/easyAdmin/animazioni/ElencoBannerMod.asp" & ParamBack

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'**** Dati generali banner
Set rs = Server.CreateObject("ADODB.Recordset")
'**** Dati generali banner
SQL = "SELECT TblBanner.BannerID, TblBanner.BannerNome, BannerTipo, BannerW, BannerH FROM TblBanner"
SQL = SQL & " WHERE BannerVisibile="&strTrue& " AND BannerSez=99 AND (BannerPos='1' OR BannerPos='3')"
rs.Open SQL, connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	rs.close
	SQL = "SELECT TblBanner.BannerID, TblBanner.BannerNome, BannerTipo, BannerW, BannerH FROM TblBanner"
	SQL = SQL & " WHERE BannerVisibile="&strTrue& " AND (ModuloID=0 OR ModuloID=1) AND BannerSez=9 AND(BannerPos='1' OR BannerPos='3')"
	rs.Open SQL, connection, adOpenStatic, adLockReadOnly
End If
If not rs.EOF Then
	BannerID = rs("BannerID")
	BannerNome = rs("BannerNome")
	BannerTipo = rs("BannerTipo")
	BannerW = rs("BannerW")
	BannerH = rs("BannerH")
	bolEsisteBanner = True
Else
	BannerID = 0
	bolEsisteBanner = False
End If
rs.close
If BannerW>SliderBoxedW Then
	CropSize = 35
Else
	CropSize = 30
End If

'*** Elenco Foto
SQL = "SELECT FotoExtra.FotoExtraID, Foto, FotoList, FotoW, FotoH, FotoVisibile, FotoUrl, FotoUrlTarget, FotoClassSpecial, FotoExtra.PageID, FotoVideoLink"
For i = 1 to LangMax
	If eval("lang"& i)= True Then
		SQL = SQL & " , FotoExtra.FotoT"&  suffix(i)&", FotoExtra.FotoD" &  suffix(i)&", FotoSubT" &  suffix(i)&", CallToAction" &  suffix(i) &", FotoVisibile"&  suffix(i)
	End If
Next
SQL = SQL & " FROM FotoExtra LEFT JOIN TblBannerRelaz "
SQL = SQL & " ON FotoExtra.FotoExtraID = TblBannerRelaz.FotoExtraID"
SQL = SQL & " WHERE TblBannerRelaz.BannerID=" & BannerID
SQL  = SQL & " ORDER BY FotoList"
'Response.Write(SQL) 
'Response.End
rs.Open SQL, connection, adOpenStatic, adLockReadOnly
If not rs.EOF Then
	arrFoto = rs.GetRows()
	TotFoto = cint(UBOUND(arrFoto,2))
Else
	TotFoto = -1
End If
rs.close
Set rs = Nothing

FotoList = TotFoto+2	'***ATTENZIONE! L'array parte da 0, quindi +2 
ConnectionChiudi()

TitoloPagina = TitoloPagina & ":  "  & BannerNome
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= TitoloPagina %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tabbox">
      <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <div class="tab-content">
        <% If TipoUtente=100 Then %>
        <div class="float-end">
          <button type="button" class="btn btn-light" onClick="window.location.href='<%= BackPage %>'"><%= etiElenco %><%= etiSlider %></button>
        </div>
        <% End If %>
        <p>Questo <%= EtiSlider %> prevede un massimo di <strong><%= CnfFotoBannerTot %></strong> immagini (layout selezionato: <strong><%= BannerTipo %></strong>). <br />
          <strong> Dimensioni <%= EtiSlider %>: Larghezza = <%= BannerW %> px  -  Altezza = <%= BannerH %> px</strong> </p>
        
        <!-- full_w -->
        
<% 	
	If bolEsisteBanner = False Then
	%>
        <div class="bg-warning bg-opacity-25">
          <p>Non è stato impostato lo  <%= EtiSlider %> per la Home Page<br>
          </p>
          <br>
          <% If TipoUtente=100 Then %>
          <div class="text-center"><a class="btn btn-secondary" href="/easyAdmin/animazioni/ElencoBannerMod.asp">Clicca qui per crearlo</a></div>
            <% End If 'TipoUtente %>
          </div>
          <% 
	Else 
        If TotFoto<(CnfFotoBannerTot-1) Then %>
          <div class="h_title1">Invia nuova immagine</div>
          <form action="/easyAdmin/animazioni/BannerAgg.asp" method="post" enctype="multipart/form-data" name="NuovaFoto" id="NuovaFoto">
            <table class="table table-bordered">
              <tr>
                <th><button type="button" id="BtnRow_0" class="btn  btn-sm  btn-info text-white" data-bs-toggle="collapse" data-bs-target="#TblRow_0" data-rigaID="0"><i class="bi bi-caret-down-square"></i></button></th>
                <th>Invia File</th>
                <td width="30"><%= FncIconHelp(MsgHelpImg)%></td>
                <td width="30"><%= FncIconRequired%></td>
                <td class="text-left"><input name="foto" type="file" id="foto"class="filestyle" data-input="false" data-btnClass="btn-secondary " data-text="&nbsp;<%= BtnScegliFile %>&nbsp;" data-badge="true" data-badgeName="badge-danger"></td>
                <td nowrap class="text-left" ><% If CnfFotoBannerMultilingua=True Then %>
                  <%= etiVisibilita %>:
                  <% For y = 1 to LangMax
				If eval("lang"& y)= True Then %>
                  <img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20"  alt="<%= ltxt(y) %>" />&nbsp;
                  <input name="FotoVisibile<%= suffix(y) %>" type="checkbox" value="1" checked="checked" />
                  &nbsp;&nbsp;&nbsp;&nbsp;
                  <% End If
			Next %>
                <% End If 'CnfFotoBannerMultilingua %></td>
                <td class="text-right" ><input type="hidden" name="BannerID" value="<%= BannerID %>" >
                  <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                  <input type="hidden" name="PageID" value="<%= PageID %>" />
                  <input type="hidden" name="BannerW" value="<%= BannerW %>" />
                  <input type="hidden" name="BannerH" value="<%= BannerH %>" />
                  <input type="hidden" name="FotoList" value="<%= FotoList %>" />
                  <button type="submit" class="btn btn-primary"><%= btnSubmit %></button>
                  </td>
              </tr>
              <tr class="hiddenRow collapse" id="TblRow_0">
                <th>&nbsp;</th>
                <td colspan="6"><table cellpadding="2" cellspacing="1" class="table table-sm table-bordered">
                    <% 
		  	For y = 1 to LangMax
				If eval("lang"& y)= True AND (CnfFotoBannerMultilingua=True OR y=LangPred) Then 
				%>
                    <% If CnfBannerTit=True Then %>
                    <tr>
                      <th><%= etiRiga1 %></th>
                      <td width="30"><% If y=LangPred Then %>
                        <%
				  If LangPred=1 Then 
                    MsgHelpImg = "Breve " & EtiTitoloFoto & "<br>" & MaxCharMsg & "100"
                  Else
                    MsgHelpImg = "Short " & EtiTitoloFoto & "<br>"& MaxCharMsg & "100"
                  End If %>
                        <%= FncIconHelp(MsgHelpImg)%>
                        <% End If %></td>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20" alt="<%= ltxt(y) %>" /></td>
                      <% End If %>
                      <td><input name="titolo<%= y %>" id="titolo<%= y %>" type="text"  class="form-control"></td>
                    </tr>
                    <% 
   End If  'CnfFotoExtraT 
   If CnfBannerSubTit = True Then %>
                    <tr>
                      <th><%= etiRiga2 %></th>
                      <td><% If y=LangPred Then %>
                        <% MsgHelpImg = etiRiga2 & "<br>" & MaxCharMsg & "100" %>
                        <%= FncIconHelp(MsgHelpImg)%>
                        <% End If %></td>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20"  alt="<%= ltxt(y) %>" /></td>
                      <% End If %>
                      <td><input name="FotoSubT<%= y %>" type="text" value="" class="form-control"></td>
                    </tr>
                    <% 
			  		
		End If 'CnfBannerSubTit


		If CnfBannerDescr = True Then  %>
                    <tr>
                      <th><%= etiRiga3 %></th>
                      <td width="30"><% If y=LangPred Then %>
                        <% MsgHelpImg = EtiDescrizione & "<br>" & MaxCharMsg & "250" %>
                        <%= FncIconHelp(MsgHelpImg)%>
                        <% End If %></td>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20"  alt="<%= ltxt(y) %>" /></td>
                      <% End If %>
                      <td><input name="Didascalia<%= y %>" id="Didascalia<%= y %>" type="text" class="form-control"></td>
                    </tr>
                    <%
		End If 'CnfFotoExtraD  
		
                 
                    
			 End If
                Next 'Lingue
        If CnfBannerLink = True Then %>
                    <tr>
                      <th>Call to Action</th>
                      <td width="30">&nbsp;</td>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30">&nbsp;</td>
                      <% End If %>
                      <td colspan="3"><div class="row">
                          <div class="col-sm-5">
                            <label>Testo bottone</label>
                            <% 
		  	For y = 1 to LangMax
				If eval("lang"& y)= True AND (CnfFotoBannerMultilingua=True OR y=LangPred) Then 
                %>
                            <br>
                  
                            <div class="float-start"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20" alt="<%= ltxt(y) %>" align="left" />&nbsp; </div>
                            
                            <input name="CalltoAction<%= y %>" type="text" class="form-control multilang" placeholder="<%= etiCliccaQui %>">
                            <br><% End If %>
             
                            <% Next %>
                          </div>
                          <div class="col-sm-5">
                            <label><%= EtiUrl %></label>
                            <br>
                            <input name="FotoExtraLink" id="FotoExtraLink" type="text" class="form-control" />
                          </div>
                          <div class="col-sm-2">
                            <label>Destinazione</label>
                            (URL)<br>
                            <select class="form-select" name="FotoExtraLinkTarget" id="FotoExtraLinkTarget">
                              <option value="0">interno al sito</option>
                              <option value="1">esterno al sito</option>
                              <option value="2">popup</option>
                            </select>
                          </div>
                        </div></td>
                    </tr>
                    <% End If %>
                    <% If CnfFotoBannerClassSpecial=True Then %>
                    <tr>
                      <th>Layout</th>
                      <td>&nbsp;</td>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td>&nbsp;</td>
                      <% End If %>
                      <td><div class="row" style="max-width:800px;">
                        <div class="col-sm-4"><label>Tema</label> <select name="FotoClassSpecial">
                        <option <%= selected(1,1) %> value="1"><%= eBSlideStile1 %></option>
                          <option <%= selected(1,2) %> value="2"><%= eBSlideStile2 %></option>
                          <option <%= selected(1,3) %> value="3"><%= eBSlideStile3 %></option>
                          </select></div>
                      <div class="col-sm-4"><label>Orizzontale</label><select name="FotoClassSpecial" >
                        <option <%= selected(0,0) %> value="0">Pieno schermo</option>
                          <option <%= selected(0,1) %> value="1">Metà sinistra</option>
                          <option <%= selected(0,2) %> value="2">Metà destra</option>
                          </select></div>
                      <div class="col-sm-4"><label>Verticale</label> <select name="FotoClassSpecial">
                          <option <%= selected(0,1) %> value="1">Alto</option>
                          <option <%= selected(0,0) %> value="0">Centrato</option>
                          <option <%= selected(0,2) %> value="2">Basso</option>
                          </select></div>
                    </div><!--//row--></td>
                    </tr>
                    <% End If %><tr>
                    <th>Video</th>
                      <td>&nbsp;</td>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td>&nbsp;</td>
                      <% End If %>
                      <td><input class="form-control" type="text" name="FotoVideoLink" value="" placeholder="Nome del file senza percorso"> </td>
                    </tr>
                  </table></td>
              </tr>
              <tr>
                <td colspan="7"></td>
              </tr>
            </table>
          </form>
          <% End If 'CnfFotoBannerTot %>
        <% End If		'bolEsisteBanner = False %>
          <br />
          <% If TotFoto>=0 Then %>
          <div class="h_title3">Immagini pubblicate:&nbsp; <%= TotFoto+1 %></div>
          <table width="100%" align="center" cellpadding="2" cellspacing="1" class="table table-striped">
            <tr>
              <th align="center">&nbsp;</th>
              <th align="text-right">FotoID</th>
              <th class="text-center"><%= etiOrdinamento %></th>
              <th width="150" align="center"><%= etiFoto %></th>
              <th>Upload <%= FncIconHelp(MsgHelpImg) %></th>
              <th width="40%">Info</th>
              <th colspan="4" class="text-center"><%= etiAzioni %></th>
            </tr>
            <%
	For i=0 TO TotFoto
		'If i>=NewsSliderFotoMax Then Exit For
		FotoList = i+1
		FotoID = arrFoto(0,i)
		foto = arrFoto(1,i)
		FotoList = arrFoto(2,i)
		FotoW = arrFoto(3,i)
		FotoH = arrFoto(4,i)
		FotoVisibile = arrFoto(5,i)
		FotoExtraLink = arrFoto(6,i)
		FotoExtraLinkTarget = arrFoto(7,i)
		FotoClassSpecial = arrFoto(8,i)
		FotoClass1 = left(FotoClassSpecial,1)
		FotoClass2 = MID(FotoClassSpecial,2,1)
		FotoClass3 = right(FotoClassSpecial,1)
		If arrFoto(9,i)>0 Then PageID = arrFoto(9,i)
    FotoVideoLink = arrFoto(10,i)
		ContaCampi = 11
		For y = 1 to LangMax
			If eval("lang"& y)= True Then
				titolo(y) = arrFoto(ContaCampi,i)
				didascalia(y) = arrFoto(ContaCampi+1,i)
				FotoSubT(y) = arrFoto(ContaCampi+2,i)
				CallToAction(y) = arrFoto(ContaCampi+3,i)
				FotoVisibilita(y) = arrFoto(ContaCampi+4,i)
				ContaCampi = ContaCampi + 5
			End If
		Next
	
		If foto="" OR IsNull(foto)  Then
			foto = NoFoto
		Else
			FotoOriginal =  eBOriginalPerc & foto
			foto = eBImgPerc & foto
		End If
		'*** sfondo riga
		If request("FotoID")=cstr(FotoID) Then
			bg = " class=""bg-success bg-opacity-25"""
		Else
			bg = ""
		End If
%>
            <form action="/easyAdmin/animazioni/BannerAgg.asp" method="post" enctype="multipart/form-data" name="FrmFoto<%= FotoID %>" id="FrmFoto<%= FotoID %>">
              <tr <%= bg %>>
                <th width="30" title="<%= BtnToggle %>" data-bs-toggle="tooltip"><button type="button" id="BtnRow_<%= FotoID %>" class="btn  btn-sm  btn-info text-white" data-bs-toggle="collapse" data-bs-target="#TblRow_<%= FotoID %>" data-rigaID="<%= FotoID %>"><i class="bi bi-caret-down-square"></i></button></th>
                <td class="text-center"><a id="<%= FotoID %>"></a><%= FotoID %></td>
                <td class="text-center"><input name="FotoList" type="text" id="FotoList" value="<%=FotoList%>" size="2" /></td>
                <td class="text-center"><% If foto<>"" Then %>
                  <a href="<%= foto %>" title="Immagine visibile al pubblico" data-bs-toggle="tooltip" data-lightbox="gallery" target="_blank"><img src="<%= EsisteImg(foto) %>" alt="<%= foto %>" title="<%= foto %>" class="img-fluid" width="150" /></a>
                  <% Else %>
                  <img src="<%= foto %>" class="img-fluid" alt="Nuova Foto" title="Nuova Foto" width="150" />
                  <% End If 'foto<>"" %></td>
                <td><input name="foto" type="file" id="foto<%= FotoID %>" class="filestyle" data-input="false" data-btnClass="btn-secondary " data-text="&nbsp;<%= BtnScegliFile %>&nbsp;" data-badge="true" data-badgeName="badge-danger" />
                  <br />
                  <span class="info"><%= arrFoto(1,i) %><br>
                  <%= FotoW %>x<%= FotoH %>px </span></td>
                <td><% If CnfFotoBannerMultilingua=True Then %>
                  <% 
				For y = 1 to LangMax
				  If eval("lang"& y)= True Then %>
                  <img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20" title="<%= ltxt(y) %>" >&nbsp;
                  <input name="FotoVisibile<%= suffix(y) %>" type="checkbox" value="1" <%= checked(1, FotoVisibilita(y)) %> />
                  &nbsp;&nbsp;&nbsp;&nbsp;
                  <% 
				  End If
				  Next %>
                  <br>
                  <% End If %>
                  <strong><%= titolo(LangPred) %></strong>
                  <% If FotoSubT(LangPred)<>"" Then %>
                  <br>
                  <em><%= FotoSubT(LangPred) %></em>
                  <% End If %>
                  <% If Didascalia(LangPred)<>"" Then %>
                  <br>
                  <%= Didascalia(LangPred) %>
                  <% End If %>
                  <% If FotoExtraLink<>"" Then %>
                  <br>
                  <% If CalltoAction(LangPred)="" Then %>
                  <%= etiCliccaQui %>
                  <% Else %>
                  <%= CalltoAction(LangPred) %>
                  <% End If %>
                  : <a href="<%= FotoExtraLink %>" target="_blank"><%= FotoExtraLink %></a>
                  <% End If %></td>
                <td width="30" align="center"><input type="hidden" name="FotoID" value="<%= FotoID %>" />
                  <input type="hidden" name="FotoCropImg" value="999" />
                  <input type="hidden" name="FotoFixedImg" value="999" />
                  <input type="hidden" name="PageID" value="<%= PageID %>" />
                  <input type="hidden" name="BannerID" value="<%= BannerID %>" />
                  <input type="hidden" name="BannerW" value="<%= BannerW %>" />
                  <input type="hidden" name="BannerH" value="<%= BannerH %>" />
                  <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                  <input type="hidden" name="FotoNomeFile" value="<%= foto %>" />
                  <input type="hidden" name="FotoAlredyUp" value="<%= arrFoto(1,i) %>" />



                  <button class="btn  btn-warning" type="submit" title="<%= etiAggiornaRiga %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise"></i></button></td>
                <td width="30" align="center"><button type="button" class="btn btn-info text-white " title="<%= EtiCropImage %>" data-bs-toggle="tooltip" onClick="window.location.href='/easyPages/Foto/FotoCrop.asp?pageid=<%= PageID %>&BannerID=<%= BannerID %>&FotoID=<%= FotoID %>&CropSize=<%= CropSize %>&ModuloID=<%= ModuloID %><%= Paramback %>'"><i class="bi bi-crop"></i></button></td>
                <td width="30" align="center"><% If FotoVisibile=True OR FotoVisibile="1" Then %>
                  <a class="btn  btn-sm btn-light" href="/easyPages/foto/FotoVisibilita.asp?campo=visibile&amp;valore=False&amp;BannerID=<%= BannerID %>&amp;FotoID=<%= FotoID %>&amp;<%= Paramback %>"> <i class="bi bi-eye fa-lg link-dark"></i></a>
                  <% Else  %>
                  <a class="btn  btn-sm btn-light" href="/easyPages/foto/FotoVisibilita.asp?campo=visibile&amp;valore=True&amp;BannerID=<%= BannerID %>&amp;FotoID=<%= FotoID %>&amp;<%= Paramback %>"> <i class="bi bi-eye-slash fa-lg grigio"></i></a>
                  <% End If %></td>
                <td width="30" align="center"><a class="btn  btn-sm btn-light" href="/easyAdmin/animazioni/FotoBannerCanc.asp?BannerID=<%= BannerID %>&amp;FotoID=<%= FotoID %>&amp;ParamBack=<%= Server.urlEncode(ParamBack) %>"><i class="bi bi-trash3 fa-lg text-danger"></i></a></td>
              </tr>
              <tr class="hiddenRow collapse" id="TblRow_<%= FotoID %>">
                <th align="center">&nbsp;</th>
                <td colspan="10" align="center"><table cellpadding="2" cellspacing="1" class="table table-sm table-bordered">
                    <% 
		  	For y = 1 to LangMax
				If eval("lang"& y)= True AND (CnfFotoBannerMultilingua=True OR y=LangPred) Then 
					%>
                    <% If CnfBannerTit = True Then %>
                    <tr>
                      <th width="91"><%= etiRiga1 %></th>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20"  alt="<%= ltxt(y) %>" /></td>
                      <% End If %>
                      <td width="234" colspan="3"><input name="titolo<%= y %>" type="text" value="<%= titolo(y) %>" class="form-control"></td>
                    </tr>
                    <% 
			  		
			 End If 'CnfFotoExtraT 
			 If CnfBannerSubTit = True Then %>
                    <tr>
                      <th><%= etiRiga2 %></th>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20"  alt="<%= ltxt(y) %>" /></td>
                      <% End If %>
                      <td colspan="3"><input name="FotoSubT<%= y %>" type="text" value="<%= FotoSubT(y) %>" class="form-control"></td>
                    </tr>
                    <% 
			  		
			 End If 'CnfFotoExtraT
			 If CnfBannerDescr = True Then 
			   %>
                    <tr>
                      <th><%= etiRiga3 %>&nbsp;</th>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20"  alt="<%= ltxt(y) %>" /></td>
                      <% End If %>
                      <td colspan="3"><input name="Didascalia<%= y %>" type="text" value="<%= Didascalia(y) %>" class="form-control"></td>
                    </tr>
                    <% 
			End If 'CnfFotoExtraD 	%>
                    <% 
				End If	'eval("lang"& i)
			Next 'For Lingue 
			If CnfBannerLink = True Then %>
                    <tr>
                      <th>Call to Action</th>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30">&nbsp;</td>
                      <% End If %>
                      <td colspan="3"><div class="row">
                          <div class="col-sm-5">
                            <label>Testo bottone</label>
                            <% 
		  	For y = 1 to LangMax
				If eval("lang"& y)= True AND (CnfFotoBannerMultilingua=True OR y=LangPred) Then 
					%>
                            <br>
                     
                            <div class="float-start"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20" alt="<%= ltxt(y) %>" align="left" />&nbsp; </div>
                
                            <input name="CalltoAction<%= y %>" type="text" value="<%= CalltoAction(y) %>" class="form-control multilang" placeholder="<%= etiCliccaQui %>">
                            <% End If %>
                            <% Next %>
                          </div>
                          <div class="col-sm-5">
                            <label><%= EtiUrl %></label>
                            <br>
                            <input name="FotoExtraLink" id="FotoExtraLink<%= FotoID %>" type="text" value="<%= FotoExtraLink %>" class="form-control" />
                          </div>
                          <div class="col-sm-2">
                            <label>Destinazione</label>
                            (URL)<br>
                            <select class="form-select" name="FotoExtraLinkTarget" id="FotoExtraLinkTarget<%= FotoID %>">
                              <option <%= selected(FotoExtraLinkTarget,0) %> value="0">interno al sito</option>
                              <option <%= selected(FotoExtraLinkTarget,1) %> value="1">esterno al sito</option>
                              <option <%= selected(FotoExtraLinkTarget,2) %> value="2">popup</option>
                            </select>
                          </div>
                        </div></td>
                    </tr>
                    <% End If %>
                    <% If CnfFotoBannerClassSpecial=True  Then  %>
                    <tr>
                      <th>Layout testi</th>
                      <% If CnfFotoBannerMultilingua=True Then %>
                      <td width="30">&nbsp;</td>
                      <% End If %>
                      <td colspan="3">
                      <div class="row" style="max-width:800px;">
                        <div class="col-sm-4"><label>Tema</label> <select name="FotoClassSpecial">
                        <option <%= selected(FotoClass1,1) %> value="1"><%= eBSlideStile1 %></option>
                          <option <%= selected(FotoClass1,2) %> value="2"><%= eBSlideStile2 %></option>
                          <option <%= selected(FotoClass1,3) %> value="3"><%= eBSlideStile3 %></option>
                          </select></div>
                      <div class="col-sm-4">
                        <label>Orizzontale </label><select name="FotoClassSpecial" >
                        <option <%= selected(FotoClass2,0) %> value="0">Pieno schermo</option>
                          <option <%= selected(FotoClass2,1) %> value="1">Metà sinistra</option>
                          <option <%= selected(FotoClass2,2) %> value="2">Metà destra</option>
                          </select></div>
                      <div class="col-sm-4"><label>Verticale</label> <select name="FotoClassSpecial">
                          <option <%= selected(FotoClass3,1) %> value="1">Alto</option>
                          <option <%= selected(FotoClass3,0) %> value="0">Centrato</option>
                          <option <%= selected(FotoClass3,2) %> value="2">Basso</option>
                          </select></div>
                    </div><!--//row-->
                      
                     </td>
                    </tr>
                    <% End If %>
                     <tr>
                      <th>Video</th>
                      <td>&nbsp;</td>
                      <td><input class="form-control" type="text" name="FotoVideoLink" value="<%= FotoVideoLink %>"> </td>
                    </tr>
                  </table></td>
              </tr>
            </form>
            <% 
Next 
%>
          </table>
          <% End If 'TotFoto %>
        
      </div><!--//tab-content--></div><!--//tabbox-->
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>