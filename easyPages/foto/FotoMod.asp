<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncGallery.asp"-->
<!--#include virtual="/easyAdmin/media/arrSceltaSlider_inc.asp"-->

<%
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/easyAdmin/dashboard/index.asp"
End If 

ModuloID = 1
bcLiv2 = etiGestione & " " & lPagina
bclink = "/easyPages/PagesElenco.asp"
UrlTutorial = "https://www.aldersoft.com/it/Pages-794/tutorial.html?video=21"

Dim TitoloNews, PageModel, GalleryPosiz, MenuLiv
Dim FotoGruppoSel, FotoGruppo, FotoList
Dim FotoVisibilita
Dim FotoCrop
Dim FotoTxt(3), etiFotoTxt(3)
Dim FotoSubT, CallToAction
Dim FotoClassSpecial, FotoClass1, FotoClass2, FotoClass3
Dim FotoExtraLink, FotoExtraLinkTarget
Dim ContaCampi
Dim conta
Dim ParamBack
Dim gruppo_i
Dim SQL, rs, SelectSQL
Dim bg, RndNumber
Dim i, y
Dim i_gruppo, i_foto
Dim TabSel

Tabsel = 4

ReDim titolo(LangMax)
Redim FotoSubT(LangMax)
ReDim didascalia(LangMax)
Redim FotoSeo(LangMax)
ReDim FotoVisibilita(LangMax)
ReDim CallToAction(LangMax)
etiFotoTxt(1) = "Fonte"
etiFotoTxt(2) = "URL Autore"
etiFotoTxt(3) = ""

Randomize()
RndNumber = Cint((999 - 1 + 1)*Rnd() + 1 )

PageID = FixNumInt(Request("PageID"),0)
If PageID=0 Then PageID = FixNumInt(Request("ID"),0)
FotoGruppoSel = FixNumInt(Request("FotoGruppoSel"),1)
'strJavascriptOnInit = strJavascriptOnInit & "$( ""#tabs"" ).tabs({ active: "& FotoGruppoSel-1 &" });" 

ParamBack = ParamPagina(Request.QueryString, "PageID")
ParamBack = ParamPagina(ParamBack, "ID")
ParamBack = ParamPagina(ParamBack, "FotoID")
ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")
ParamBack = ParamPagina(ParamBack, "FotoGruppo")
ParamBack = ParamPagina(ParamBack, "VediAdmin")
ParamBack = ParamPagina(ParamBack, "t")

'If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'la funzione restituisce il ? iniziale
BackPage = "/easyPages/PagesElenco.asp?" & ParamBack

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

''***Dati generali pagina
SQL = "SELECT Titolo" & LangAreaPred &", Pages.MenuLiv, Pages.PageGallery, Pages.GalleryPosiz, Pages.CategoriaID, TblRelazioni.AnimazID, CategoriaCOD"
SQL = SQL & " FROM ((Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID) LEFT JOIN TblRelazioni ON Pages.PageID=TblRelazioni.PageID) LEFT JOIN Categoria ON Pages.CategoriaID=Categoria.CategoriaID WHERE Pages.PageID=" & PageID

rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If not rs.EOF Then
	TitoloNews = rs("Titolo"& LangAreaPred)
	MenuLiv = rs("MenuLiv")
	PageModel = rs("PageGallery")
	AnimazID = rs("AnimazID")
	GalleryPosiz = rs("GalleryPosiz")
	CategoriaID = rs("CategoriaID")
	CategoriaCOD = rs("CategoriaCOD")
Else
	errore = errore + 1
End If
rs.close

If Instr(ParamBack,"CategoriaCOD")=0 AND errore=0 Then ParamBack = ParamBack & "&CategoriaCOD=" & CategoriaCOD
'*** modello Pagina
If PageModel="" OR IsNull(PageModel) OR PageModel = 0 Then 
	SQL = "UPDATE Pages SET PageGallery=" &  PageGalleryPred  & " WHERE Pages.PageID=" & PageID
	Connection.Execute SQL
	PageModel = PageGalleryPred
End If

'*** Elenco foto
totFoto = -1    'non rimuovere
SelectSQL = " WHERE FotoExtra.PageID=" & PageID
arrFotoCrea SelectSQL
SET rs = Nothing
ConnectionChiudi()

TitoloPagina = etiImmagini
TitoloPagina = "<em>"& TitoloPagina &"</em>: " & TitoloNews
pageMetaTitle = CDSN & " "& etiPDC&": " & etiImmagini
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->

<!-- InstanceBeginEditable name="head" -->
<style>
/* CSS preimage*/
.prev_container,{
	/*overflow: auto;*/
	width: 120px;
	height: 80px;
	margin:0;
}
.prev_thumb{
	width: 120px;
	height: 80px;
	border:1px dotted blue;
}
</style>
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
          <div class="panel panel-info">
            <div class="panel-heading">
              <h4 class="panel-title"><%= etiImmagini %>: <%= etiScegliLayout %> (<%= opzNewsSliderEti1 %>)</h4> 
            </div>
            <div class="panel-body">
              <% If PageID=0 or errore>0 Then %>
              <div class="alert alert-warning">
                <p><%= msgPageNotFound %></p>
              </div>
              <% Else %>
              <p>
                <% If lang>1 Then %>
                This tool manages the images slider and other layout options.
                <% Else %>
                In questa pagina sono state pubblicate <strong><%= TotFoto+1 %></strong> immagini su <strong><%= NewsSliderFotoMax %></strong> previste. <br>
                Le immagini saranno visualizzate seconto il layout selezionato: puoi vedere alcuni esempi delle impostazioni predefinite <a href="https://www.aldersoft.com/it/Pages-796/esempi-photo-gallery.html" target="_blank"><i class="fas fa-lg fa-external-link" aria-hidden="true"></i> seguendo questo link</a>
                <% End If %>
              </p>         
              <form action="/easyPages/foto/ModelloGalleryAgg.asp" method="post" name="ModificaGallery" id="ModificaGallery">
                <table class="table table-bordered" cellspacing="2" cellpadding="5" >
                  <tr>
                    <td width="30" class="text-right">1</td>
                    <td width="200" nowrap="nowrap" ><% If TipoUtente=100 Then %>
                      <a href="/easyPages/foto/FotoAnimaz.asp?PageID=<%= PageID %><%= paramback %>">Scegli il layout delle immagini</a> per la raccolta <strong><%= eval("opzNewsSliderEti1") %></strong>
                      <% Else %>
                      Scegli il layout per la raccolta <strong><%= ("opzNewsSliderEti1") %></strong>
                      <% End If %></td>
                    <td width="80%" align="left" ><select class="form-select" name="PageGallery" id="PageGallery">
                        <% For i=0 To Ubound(arrAnimaz,2) 
						If arrAnimaz(1,i)<>"" Then
						%>
                        <option value="<%= arrAnimaz(0,i) %>" <%= selected(arrAnimaz(0,i), PageModel) %>><%= arrAnimaz(1,i) %></option>
                        <% 
						End If
					Next %>
                      </select></td>
                  </tr>
                  <tr>
                    <td class="text-right">2</td>
                    <td ><span class="text-center"><%= etiPosizione %></span></td>
                    <td ><select class="form-select" name="GalleryPosiz" id="GalleryPosiz">
                        <option value="0" <%= selected(GalleryPosiz,0) %>>Pagina a Parte</option>
                        <option value="1" <%= selected(GalleryPosiz,1) %>>Sopra il testo</option>
                        <option value="2" <%= selected(GalleryPosiz,2) %>>Sotto il testo</option>
                        <option value="3" <%= selected(GalleryPosiz,3) %>>A sinistra del testo</option>
                        <option value="4" <%= selected(GalleryPosiz,4) %>>A destra del testo</option>
                      </select></td>
                  </tr>
                  <tr>
                    <td class="text-right">&nbsp;</td>
                    <td >&nbsp;</td>
                    <td >&nbsp;
                      <input name="PageID" type="hidden" id="PageID" value="<%= PageID %>" />
                      <input name="ParamBack" type="hidden" id="ParamBack" value="<%= ParamBack %>" />
                      &nbsp;
                      <button type="submit" class="btn btn-sm btn-info text-white"><%= BtnSalvaDati %></button></td>
                  </tr>
                </table>
              </form>
              <% End If 'PageID=0 %>
            </div>
            <!--panel body--> 
          </div>
          <!--panel-->
           
  <% 
  If PageID>0 Then 
	'*** Verifica Max foto
	If TotFoto<NewsSliderFotoMax-1 Then 
		FotoList = 1
		For i = 0 to TotFoto
			If arrFoto(9,i) = FotoGruppoSel Then
			FotoList = FotoList +1
			End If
		Next
	%>
          <form action="FotoAgg.asp" method="post" enctype="multipart/form-data" class="form-default" name="FrmFotoRiga_0" id="FrmFotoRiga_0">
            <div class="panel panel-default">
              <div class="panel-heading bg-arancio">
                <h4 class="panel-title"><%= BtnAdd %> &nbsp;<%= etiFoto %></h4>
              </div>
              <table cellpadding="2" cellspacing="1" class="table table-sm table-striped">
                <thead>
                  <tr>
                    <th>&nbsp;</th>
                    <% If NewsSliderGruppiMax>1 Then %>
                    <th><span class="text-center"><%= etiRaccolta %></span></th>
                    <% End If %>
                    <th><%= etiAnteprima %> <%= FncIconHelp("Anteprima immagine: attenzione: <strong>l'immagine non è stata ancora inviata sul server!</strong>") %></th>
                    <th>Upload &nbsp;<%= FncIconHelp(MsgHelpImg) %></th>
                    <th class="text-right"><%= etiCrop %> <%= FncIconHelp(MsgCropImage) %></th>
                    <th><%'= etiTitolo %></th>
                    <th width="180" class="text-center"><% If ModMultiLingua=True Then %>
                      <%= etiVisibilita %>
                      <% End If %></th>
                    <th class="text-right"><%'= etiAzioni %></th>
                  </tr>
                </thead>
                <tbody>
                  <tr>
                    <td title="<%= BtnToggle %>" data-bs-toggle="tooltip"><button type="button" id="BtnRow_0" class="btn btn-sm btn-info text-white" data-bs-toggle="collapse" data-bs-target="#TblRow_0" data-rigaID="0"><i class="bi bi-plus-square"></i></button></td>
                    <% If NewsSliderGruppiMax>1 Then %>
                    <td><select class="form-select" name="FotoGruppo" id="FotoGruppo">
                        <% For i=1 to NewsSliderGruppiMax%>
                        <option value="<%= i %>" <%= selected(FotoGruppoSel,i) %>><%= Eval("opzNewsSliderEti"&i) %></option>
                        <% Next %>
                      </select></td>
                    <% End If %>
                    <td class="text-center"><div class="cont-ico">
                        <div id="prev_foto"></div>
                      </div></td>
                    <td><input name="foto" id="foto" type="file" class="filestyle" data-input="false" data-btnClass="btn-secondary btn-sm" data-text="&nbsp;<%= BtnScegliFile %>&nbsp;" data-badge="true" data-badgeName="badge-danger"></td>
                    <td class="text-right"><input name="FotoCrop" type="checkbox" id="FotoCrop" value="1" <%= checked(CropImmagine, 1)%> /></td>
                    <td><% If TipoUtente=999 Then %>
                      <div class="input-group">
                        <% If ModMultiLingua=True Then %>
                        <div class="col-sm-1"><img src="/easyAdmin/common/lang/flag_<%= l(LangPred) %>.png" width="20" height="20" alt="<%= ltxt(LangPred) %>" /></div>
                        <% End If %>
                        <div class="col-sm-11">
                          <input name="titolo<%= LangPred %>" id="titolo<%= LangPred %>" type="text" size="30" />
                          <div id="chars"></div>
                          <% CheckLunghezzaTesto "titolo"& LangPred, 100 %>
                        </div>
                      </div>
                      <% End If %></td>
                    <td width="180" class="text-center" ><% If ModMultiLingua=True Then %>
                      <% For y = 1 to LangMax
				If eval("lang"& y)= True Then %>
                      <img src="/easyAdmin/common/lang/flag_<%= l(y) %>.png" width="20"  alt="<%= ltxt(y) %>" />&nbsp;
                      <input name="FotoVisibile<%= suffix(y) %>" type="checkbox" value="1" checked="checked" />
                      &nbsp;&nbsp;&nbsp;&nbsp;
                      <% End If
			Next %>
                      <% End If 'CnfFotoBannerMultilingua %></td>
                    <td class="text-right"><input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                      <input name="PageID" type="hidden" value="<%= PageID %>" />
                      <input name="FotoList" type="hidden" id="FotoList" value="<%= FotoList %>" />
                      <button type="submit" class="btn btn-sm btn-primary"><i class="bi bi-plus-square"></i> &nbsp;<%= EtiInviaImg %></button></td>
                  </tr>
                  <tr class="hiddenRow collapse" id="TblRow_0">
                    <td>&nbsp;</td>
                    <td colspan="7"><table cellpadding="2" cellspacing="1" class="table table-sm">
                        <% 
		  	For i = 1 to LangMax
				If eval("lang"& i)= True Then 
					%>
                        <tr>
                          <td ><div class="row">
                              <div class="col-sm-4">
                                <% If CnfFotoExtraT = True Then  %>
                                <label><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif" alt="<%= ltxt(i) %>" > <%= etiTitolo %></label>
                                <input class="form-control multilang" name="titolo<%= i %>" type="text">
                                &nbsp;
                                <% CheckLunghezzaTesto "frm" & FotoID & "titolo"& i , 100 %>
                                <label><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif" alt="<%= ltxt(i) %>" > <%= etiSottoTitolo %></label>
                                <input class="form-control multilang" name="FotoSubT<%= i %>" type="text">
                                &nbsp;
                                <% CheckLunghezzaTesto "frm" & FotoID & "FotoSubT"& i , 100 %>                         
                             
                             
                              </div>
                              <!--//col-->
                              <%  End If 'LangPred<>i %>
                              <% If CnfFotoExtraD=True Then %>
                              <div class="col-sm-4">
                                <label><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif" alt="<%= ltxt(i) %>" > <%= EtiDescrizione %></label>
                                <textarea class="form-control multilang" name="Didascalia<%= i %>" cols="43" rows="2" ></textarea>
                                <% CheckLunghezzaTesto "frm"& FotoID & "Didascalia" & i, 300 %>
                                <div id="chars"></div>
                              </div>
                              <!--//col-->
                              <% End If  'CnfFotoExtraD %>
                              <div class="col-sm-4">
                                <label><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif" alt="<%= ltxt(i) %>" > <%= EtiKeywords %></label>
                                <textarea class="form-control multilang" name="FotoSEO<%= i %>" cols="43" rows="2" ></textarea>
                                <% CheckLunghezzaTesto "frm"& FotoID & "FotoSeo" & i, 100 %>
                                <div id="chars"></div>
                              </div>
                            </div></td>
                        </tr>
                        <% End If	'eval("lang"& i)
			Next 'For Lingue 
%>
                      </table>
                      &nbsp;</td>
                  </tr>
                </tbody>
              </table>
            </div>
            <!--panel-->
          </form>
          <% 
End If 'TotFoto<NewsSliderFotoMax-1

If NewsSliderGruppiMax>0 Then 
	If NewsSliderFotoMax>0 Then 
%>
          <!--NAvigazione per gruppi/slide-->
          
            <% If NewsSliderGruppiMax>1 Then %>
            <ul id="tabs" class="nav nav-tabs" role="tablist">
              <%
              For i_gruppo=1 To NewsSliderGruppiMax 
              %>
              <li class="nav-item" role="presentation">
              <a class="nav-link <%= FncItemActive(FixNumInt(FotoGruppoSel,0), i_gruppo) %>" data-bs-toggle="tab" data-bs-target="#tabs-<%= i_gruppo %>" type="button" role="tab" aria-controls="tabs-<%= i_gruppo %>"><%= eval("opzNewsSliderEti"& i_gruppo) %></a>
              </li>
              <%  Next %>
            </ul>
            <div id="tabs" class="tab-content">
            <% 
            End If 'NewsSliderGruppiMax>1 

            '***Mostra foto suddivise per gruppo
            For i_gruppo=1 To NewsSliderGruppiMax
            %>
            <div id="tabs-<%= i_gruppo %>" class="tab-pane fade <%= CollapseShow(FixNumInt(FotoGruppoSel,0), i_gruppo) %>"  role="tabpanel" aria-labelledby="tabs-<%= i_gruppo %>" tabindex="<%= i_gruppo%>">
              <div class="text-right mb-3">
                <% If TotFoto>-1 Then %>
                <button type="button" class="btn btn-secondary" onClick="goToURL('parent','/easyAdmin/media/MultiIcoRedim.asp?ModuloID=1&PageID=<%= PageID %>&FotoGruppoSel=<%= i_gruppo  %><%= paramback %>');return false"><i class="bi bi-arrow-clockwise"></i> <%= EtiRicrea %>&nbsp; <%= etiAnteprima %></button>
                &nbsp;&nbsp;&nbsp;&nbsp;
                <button type="button" class="btn btn-secondary" onClick="goToURL('parent','/easyPages/foto/MultiFotoRedim.asp?PageID=<%= PageID %>&PageModel=<%= PageModel %>&FotoGruppoSel=<%= i_gruppo  %><%= paramback %>');return false"><i class="bi bi-arrow-clockwise"></i> <%= etiRicrea %>&nbsp; <%= etiFoto %></button>
                &nbsp;&nbsp;&nbsp;&nbsp;
                <button type="button" class="btn btn-info text-white" onClick="goToURL('parent','/easyAdmin/media/MultiFotoSposta.asp?PageID=<%= PageID %>&FotoGruppoSel=<%= i_gruppo  %><%= paramback %>');return false"><i class="bi bi-lightning"></i> Operazioni batch</button>
                &nbsp;&nbsp;&nbsp;&nbsp;
                <% End If 'TotFoto>-1 %>
                <% If TotFoto<NewsSliderFotoMax-1 Then  %>
                <button type="button" class="btn btn-warning" onClick="goToURL('parent','/easyPages/foto/FotoMultiUpload.asp?PageID=<%= PageID %>&FotoGruppoSel=<%= i_gruppo  %><%= paramback %>');return false"><i class="bi bi-cloud-upload"></i> Upload multiplo</button>
                <% End If %>
              </div>
             
              <% If TotFoto>-1 Then %>
              <div class="panel panel-default">
                <div class="panel-heading bg-azzurro">
                  <h4 class="panel-title"><%= etiRaccolta %>:&nbsp; <%= eval("opzNewsSliderEti"& i_gruppo) %></h4>
                </div>
                <table width="100%" align="center" cellpadding="2" cellspacing="1" class="table table-sm table-bordered table-striped">
                  <tr>
                    <th colspan="2" class="text-center">FotoID</th>
                    <th width="60" class="text-center"><%= etiPosizione %></th>
                    <th width="180" class="text-center"><%= etiAnteprima %></th>
                    <th width="80" nowrap="nowrap" class="text-center" >Upload &nbsp;<%= FncIconHelp(MsgHelpImg) %></th>
                    <th width="100" nowrap="nowrap" class="text-center"><%= etiOrientamento %>&nbsp;<%= FncIconHelp("Ruota l'immagine originale e ricrea le icone") %></th>
                    <th width="50" class="text-center"><%= etiRicrea %></th>
                    <th width="50" class="text-center"><%= etiCrop %></th>
                    <th class="text-left"><%= etiDettagli %></th>
                    <th width="180" class="text-center"><% If ModMultiLingua=True Then %>
                      <%= etiVisibilita %>
                      <% End If %></th>
                    <th colspan="4" class="text-center"><%= etiAzioni %></th>
                  </tr>
                  <%
For i_foto=0 to TotFoto
	'If i_foto>=NewsSlideFotoMax Then Exit For

	'Filtra per Gruppo
	If arrFoto(9,i_foto)= i_gruppo Then 
		fotom = ""
		foto = ""
	'If i_foto<=TotFoto Then 
		FotoID = arrFoto(0,i_foto)
		Foto = arrFoto(1,i_foto)
		FotoList = arrFoto(2,i_foto)
		FotoW = arrFoto(3,i_foto)
		FotoH = arrFoto(4,i_foto)
		FotoZoom = arrFoto(5,i_foto)
		FotoZoomW = arrFoto(6,i_foto)
		FotoZoomH  = arrFoto(7,i_foto)
		FotoGruppo = arrFoto(9,i_foto)
		FotoCrop = arrFoto(10,i_foto)
		FotoExtraLink = arrFoto(11,i_foto)
		FotoExtraLinkTarget= arrFoto(12,i_foto)
		FotoClassSpecial= arrFoto(13,i_foto)
    FotoTxt(1) = arrFoto(14,i_foto)
    FotoTxt(2) = arrFoto(15,i_foto)
    FotoTxt(3) = arrFoto(16,i_foto)

    '*** coorezione eerori prepgessi
    If isNumeric(FotoTxt(1)) Then FotoTxt(1) = ""
    If isNumeric(FotoTxt(2)) Then FotoTxt(2) = ""

		ContaCampi = 16
		For i = 1 to LangMax
			If eval("lang"& i)= True Then
				ContaCampi = ContaCampi + 1
				titolo(i) = arrFoto(ContaCampi,i_foto)
				ContaCampi = ContaCampi + 1
				FotoSubT(i) = arrFoto(ContaCampi,i_foto)
				ContaCampi = ContaCampi + 1
				didascalia(i) = arrFoto(ContaCampi,i_foto)
				ContaCampi = ContaCampi + 1
				FotoSeo(i) = arrFoto(ContaCampi,i_foto)
				ContaCampi = ContaCampi + 1
				FotoVisibilita(i) = arrFoto(ContaCampi,i_foto)
				ContaCampi = ContaCampi + 1
				CallToAction(i) = arrFoto(ContaCampi,i_foto)
			End If
		Next
	'End If
	If foto<>"" Then fotom = replace(foto,".","_m.")
	If fotom="" OR IsNull(fotom)  Then
		fotom = NoFoto
	Else
		fotom = modPercFile & "thumb/"& fotom
	End If
	If IsNull(FotoZoom) Then FotoZoom = 0
	If foto<>"" AND FotoZoom>"0" Then
		FotoZoomSrc = modPercFile & "zoom/" & replace(foto,".","_z.")
	Else
		FotoZoomSrc = ""
	End If
	foto = modPercFile & foto
	If request("FotoID")=cstr(FotoID) Then
		bg = " class=""bg-success bg-opacity-25"""
	Else
		bg = ""
	End If
  FotoClass1 = left(FotoClassSpecial,1)
  FotoClass2 = MID(FotoClassSpecial,2,1)
  FotoClass3 = right(FotoClassSpecial,1)
	conta = 1
  %>
                  <form action="/easyPages/foto/FotoAgg.asp" method="post" enctype="multipart/form-data" name="FrmFoto<%= i_gruppo %>_<%= FotoList %>" id="FrmFoto<%= i_gruppo %>_<%= FotoList %>">
                    <tr <%= bg %>>
                      <td width="30" title="<%= BtnToggle %>" data-bs-toggle="tooltip"><button type="button" id="BtnRow_<%= FotoID %>" class="btn btn-sm btn-info text-white" data-bs-toggle="collapse" data-bs-target="#TblRow_<%= FotoID %>" data-rigaID="<%= FotoID %>"><i class="bi bi-plus-square"></i></button></td>
                      <td width="40" class="text-right"><a name="<%= FotoID %>" id="<%= FotoID %>">&nbsp;</a><strong><%= FotoID %></strong></td>
                      <td width="120" class="text-center">
                        <% If NewsSliderGruppiMax>1 Then %>
                        <select class="form-select" name="FotoGruppo" id="FotoGruppo">
                          <% For i=1 to NewsSliderGruppiMax%>
                          <option value="<%= i %>" <%= selected(FotoGruppo,i) %>><%= Eval("opzNewsSliderEti"&i) %></option>
                          <% Next %>
                        </select>
                        <% End If %>
                        <input class="form-control mt-1 text-right" name="FotoList" type="text" id="NewList" value="<%=FotoList%>">
                      </td>
                      <td width="120" class="text-center">
                        <a class="thumbnail" href="#" data-bs-toggle="modal" data-title="<%= etiGallery %>" data-caption="<%= arrFoto(1,i_foto) %>" data-image="<%= Foto %>" data-image-id="" data-bs-target="#image-gallery">
                          <img src="<%= fotom %>?<%= RndNumber %>"" class="img-fluid" title="<%= arrFoto(1,i_foto) %>" data-bs-toggle="tooltip">
                        </a>
                        <div id="prev_foto<%= FotoID %>"></div>
                      </td>
                      <td class="text-center">
                        <input name="foto" id="foto<%= FotoID %>" type="file" class="filestyle" data-input="false" data-btnClass="btn-secondary btn-sm" data-text="&nbsp;<%= BtnScegliFile %>&nbsp;" data-badge="true" data-badgeName="badge-danger">
                      </td>
                      <td class="text-center" >
                        <a title="<%= etiFlipHorizontal %>" data-bs-toggle="tooltip" class="btn btn-sm btn-secondary margin-bottom-10" href="/easyAdmin/media/FotoElabora.asp?PageID=<%= PageID %>&f=<%= arrFoto(1,i_foto) %>&amp;axis=y&FotoGruppoSel=<%= FotoGruppo %><%= ParamBack %>"><i class="fas fa-arrows-alt-h"></i></a>
                        <a class="btn btn-sm btn-secondary margin-bottom-10" title="<%= etiFlipVertical %>" data-bs-toggle="tooltip" href="/easyAdmin/media/FotoElabora.asp?PageID=<%= PageID %>&f=<%= arrFoto(1,i_foto) %>&amp;axis=x&FotoGruppoSel=<%= FotoGruppo %><%= ParamBack %>"><i class="fas fa-arrows-alt-v" aria-hidden="true"></i></a>
                        <a title="<%= etiRotate %> 90" data-bs-toggle="tooltip" class="btn btn-sm btn-secondary margin-bottom-10" href="/easyAdmin/media/FotoElabora.asp?PageID=<%= PageID %>&f=<%= arrFoto(1,i_foto) %>&amp;angle=90&FotoGruppoSel=<%= FotoGruppo %><%= ParamBack %>"><i class="fas fa-retweet"></i>
                        </a>
                      </td>
                      <td class="text-center" >
                        <input name="FotoUpd" type="checkbox"  title="Aggiorna tutte le visualizzazioni disponibili dell'immagine" data-bs-toggle="tooltip" id="FotoUpd" value="1">
                      </td>
                      <td class="text-center" >
                        <input name="FotoCrop" type="checkbox" id="FotoCrop" title="Adatta immagine alle proporzioni del contenitore" data-bs-toggle="tooltip" value="1" <%= checked(FotoCrop,1)%> />
                        <input name="FotoCropOld" type="hidden"  value="<%= FotoCrop %>"  />
                      </td>
                      <td><!-- RIEPILOGO TESTI-->
                      <%= titolo(LangPred) %>
                      <% If FotoSubT(LangPred)<>"" Then %>
                      <strong><%= FotoSubT(LangPred) %></strong><br>
                      <% End If %>
                        <% If Didascalia(LangPred)<>"" Then %>
                        <br>
                        <%= Didascalia(LangPred) %>
                        <% End If %>
                        <br>
                        <%= FotoSEO(LangPred) %>
                        <% If TipoUtente=999 Then %>
                        <% If ModMultiLingua=True Then %>
                        <div class="input-group">
                          <div class="col-sm-1"><img src="/easyAdmin/common/lang/flag_<%= l(LangPred) %>.png" width="20" height="20" alt="<%= ltxt(LangPred) %>" /></div>
                          <% End If %>
                          <div class="col-sm-11">
                            <input name="titolo<%= LangPred %>" id="titolo<%= LangPred %>" type="text" value="<%= titolo(LangPred) %>" size="30" />
                            <div id="chars"></div>
                            <% CheckLunghezzaTesto "titolo"& LangPred, 100 %>
                          </div>
                        </div>
                        <% End If %>
                        <div class="info"><%= Foto %><br>
                          <a class="linkfoto" style="margin-bottom: 0px;" href="#" data-bs-toggle="modal" data-title="<%= etiGallery %>" data-caption="<%= arrFoto(1,i_foto) %>" data-image="<%= Foto %>" data-image-id="<%= FotoID %>" data-bs-target="#image-gallery"><%= FotoW %>x<%= FotoH %>px</a>
                          <% If FotoZoom>"0" Then %>
                          <br />
                          <a href="<%= FotoZoomSrc %>" title="Immagine visibile come zoom" data-bs-toggle="tooltip" data-lightbox="zoom" target="_blank"><%= FotoZoomW %>x<%= FotoZoomH %>px</a>
                          <% End If %>
                        </div></td>
                      <td class="text-center" ><% If ModMultiLingua=True Then %>
                        <% 
				For i = 1 to LangMax
				  If eval("lang"& i)= True Then %>
                        <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" title="<%= ltxt(i) %>" >&nbsp;
                        <input name="FotoVisibile<%= suffix(i) %>" type="checkbox" value="1" <%= checked(1, FotoVisibilita(i)) %> />
                        &nbsp;&nbsp;
                        <% 
				  End If
				  Next %>
                        <br>
                        <% End If %></td>
                      <td width="30" ><input type="hidden" name="CategoriaID" value="<%= CategoriaID %>" />
                        <input type="hidden" name="FotoID" value="<%= FotoID %>" />
                        <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
                        <input type="hidden" name="PageID" value="<%= PageID %>" />
                        <input type="hidden" name="FotoAlredyUp" value="<%= arrFoto(1,i_foto) %>" />
                        <button class="btn btn-sm btn-warning" type="submit" title="<%= etiModifica %>&nbsp;riga" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise"></i></button></td>
                      <td width="30" ><button type="button" class="btn btn-sm btn-info text-white" title=" <%= EtiCropImage %>" data-bs-toggle="tooltip" onClick="window.location.href='/easyPages/Foto/FotoCrop.asp?PageID=<%= PageID %>&FotoID=<%= FotoID %>&amp;FotoGruppoSel=<%= i_gruppo %><%= Paramback %>'"><i class="bi bi-crop"></i></button></td>
                      <td width="30" ><% If arrFoto(8,i_foto)=bolTrue Then %>
                        <a class="btn btn-sm btn-secondary text-white" href="/easyPages/foto/FotoVisibilita.asp?campo=visibile&amp;valore=False&amp;PageID=<%= PageID %>&amp;FotoID=<%= FotoID %>&amp;FotoGruppoSel=<%= i_gruppo %>" title="<%= etiVisibileON %>" data-bs-toggle="tooltip"><i class="bi bi-eye fa-lg"></i></a>
                        <% Else  %>
                        <a class="btn btn-sm btn-secondary text-white" href="/easyPages/foto/FotoVisibilita.asp?campo=visibile&amp;valore=True&amp;PageID=<%= PageID %>&amp;FotoID=<%= FotoID %>&amp;FotoGruppoSel=<%= i_gruppo %>" title="<%= etiVisibileOFF %>" data-bs-toggle="tooltip"><i class="bi bi-eye-slash fa-lg"></i></a>
                        <% End If %></td>
                      <td width="30" ><a class="btn btn-sm btn-danger text-white" title="<%= etiCancella %>&nbsp;riga" data-bs-toggle="tooltip" href="/easyAdmin/media/FotoCanc.asp?PageID=<%= PageID %>&amp;FotoID=<%= FotoID %>&amp;FotoGruppoSel=<%= i_gruppo %>&amp;ParamBack=<%= Server.urlEncode(ParamBack) %>"><i class="fas fa-trash-alt fa-lg"></i></a></td>
                    </tr>
                    <tr class="hiddenRow collapse" id="TblRow_<%= FotoID %>">
                      <td colspan="2">&nbsp;</td>
                      <td colspan="12">
                      <table class="table table-sm table-bordered">
                          <% 
		  	For i = 1 to LangMax
				If eval("lang"& i)= True Then 
					%>
        <tr>
          <td ><div class="row">
              <% If CnfFotoExtraT=True Then  %>
              <div class="col-sm-4">
                <label><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif"  alt="<%= ltxt(i) %>"> <%= etiTitolo %></label>
                <div class="input-group mb-1">
                  <input name="titolo<%= i %>" id="frm<%= FotoID %>titolo<%= i %>" type="text" class="form-control multilang" value="<%= titolo(i) %>">
                  <% CheckLunghezzaTesto "frm" & FotoID & "titolo"& i , 100 %>
                </div>
                
                
                <label><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif"  alt="<%= ltxt(i) %>"> <%= etiSottoTitolo %></label>
                <div class="input-group mb-1">
                  <input name="FotoSubT<%= i %>" id="frm<%= FotoID %>FotoSubT<%= i %>" type="text" class="form-control multilang" value="<%= FotoSubT(i) %>">
                  <% CheckLunghezzaTesto "frm" & FotoID & "FotoSubT"& i , 100 %>
               </div> 
                
              </div>
              <!--//col-->
              <% End If 'CnfFotoExtraT %>
              <% If CnfFotoExtraD = True Then %>
              <div class="col-sm-4">
                <label><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif"  alt="<%= ltxt(i) %>"> <%= EtiDescrizione %></label>
                <div class="input-group mb-1">
                  <textarea class="form-control" name="Didascalia<%= i %>" cols="43" rows="2" id="frm<%= FotoID %>Didascalia<%= i %>"><%= Didascalia(i) %></textarea>
                  <% CheckLunghezzaTesto "frm"& FotoID & "Didascalia" & i, 300 %>
                </div>
              </div>
              <!--//col-->
              <% End If 'CnfFotoExtraD %>
              <div class="col-sm-4">
                <label><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.gif"  alt="<%= ltxt(i) %>"> <%= EtiKeywords %></label>
                <div class="input-group mb-1">
                  <textarea class="form-control" name="FotoSeo<%= i %>" cols="43" rows="2" id="frm<%= FotoID %>FotoSeo<%= i %>"><%= FotoSeo(i) %></textarea>
                  <% CheckLunghezzaTesto "frm"& FotoID & "FotoSeo" & i, 100 %>
                </div>
              </div>
              <!--//col--></div>
            
            <!--//row--></td>
        </tr>
        <% End If	'eval("lang"& i)
			Next 'For Lingue 
%>
    <tr>
      <td><div class="row">
          <div class="col-sm-5">
            <label>Call to Action</label>
            <% 
		  	For y = 1 to LangMax
          If eval("lang"& y)= True Then 
            %>
            <div class="input-group mb-1">
              <% If ModMultiLingua = True Then 'CnfFotoBannerMultilingua%>
              <span class="input-group-text"><img src="/easyAdmin/common/lang/flag_<%= l(y) %>.gif"  alt="<%= ltxt(y) %>"></span>
              <% End If %>
              <input name="CalltoAction<%= y %>" type="text" class="form-control" value="<%= CalltoAction(y) %>" placeholder="<%= etiCliccaQui %>">
            </div>
            <% 
          End If 
        Next %>
          </div>
          <div class="col-sm-5">
            <label><%= EtiUrl %></label>
            <br>
            <input name="FotoExtraLink" id="FotoExtraLink" value="<%= FotoExtraLink %>" type="text" class="form-control" />
          </div>
          <div class="col-sm-2">
            <label>Destinazione</label>
            (URL)<br>
            <select class="form-select" name="FotoExtraLinkTarget" id="FotoExtraLinkTarget">
              <option value="0" <%= selected(FotoExtraLinkTarget,"0") %>>interno al sito</option>
              <option value="1" <%= selected(FotoExtraLinkTarget,"1") %>>esterno al sito</option>
              <option value="2" <%= selected(FotoExtraLinkTarget,"2") %>>popup</option>
            </select>
          </div>
        </div></td>
    </tr>
  <% If CnfFotoBannerClassSpecial=True AND Fotogruppo>1 Then  %>
    <tr>
        <td>Layout slide
            <div class="row">
              <div class="col-sm-4">
                <label>Tema</label> 
                <select class="select-control" name="FotoClassSpecial">
                <option <%= selected(FotoClass1,1) %> value="1"><%= eBSlideStile1 %></option>
                <option <%= selected(FotoClass1,2) %> value="2"><%= eBSlideStile2 %></option>
                <option <%= selected(FotoClass1,3) %> value="3"><%= eBSlideStile3 %></option>
                </select>
              </div>
              <div class="col-sm-4">
                <label>Orizzontale </label>
                <select  class="select-control" name="FotoClassSpecial" >
                <option <%= selected(FotoClass2,0) %> value="0">Pieno schermo</option>
                <option <%= selected(FotoClass2,1) %> value="1">Metà sinistra</option>
                <option <%= selected(FotoClass2,2) %> value="2">Metà destra</option>
                </select>
              </div>
              <div class="col-sm-4">
                <label>Verticale</label> 
                <select name="FotoClassSpecial">
                <option <%= selected(FotoClass3,1) %> value="1">Alto</option>
                <option <%= selected(FotoClass3,0) %> value="0">Centrato</option>
                <option <%= selected(FotoClass3,2) %> value="2">Basso</option>
                </select>
              </div>
            </div><!--//row-->

        </td>
    </tr>
<% End If %>
<tr>
  <td>
    <div class="row">
    <% If etiFotoTxt(1)<>"" Then %>
      <div class="col-sm-4">
       <label for="FotoTxt1" class="form-label"><%= etiFotoTxt(1)%></label>
        <input type="text" class="form-control" id="FotoTxt1" name="FotoTxt1" placeholder="<%= etiFotoTxt(1)%>" value="<%= FotoTxt(1)%>">
      </div>
      <% End If %>
      <% If etiFotoTxt(2)<>"" Then %>
      <div class="col-sm-4">
        <label for="FotoTxt2" class="form-label"><%= etiFotoTxt(2)%></label>
        <input type="text" class="form-control" id="FotoTxt2" name="FotoTxt2" placeholder="<%= etiFotoTxt(2)%>" value="<%= FotoTxt(2)%>">
      </div>
      <% End If %>
      <% If etiFotoTxt(3)<>"" Then %>
      <div class="col-sm-4">
        <label for="FotoTxt1" class="form-label"><%= etiFotoTxt(3)%></label>
        <input type="text" class="form-control" id="FotoTxt3" name="FotoTxt3" placeholder="<%= etiFotoTxt(3)%>" value="<%= FotoTxt(3)%>">
      </div>
      <% End If %>
    </div>
  </td>
  </tr>

  <tr>
    <td><% If AdvUploadFoto = True AND TipoUtente=100 Then %>
      <label>Origine File (solo aldersoft)</label>
      <table width="100%" cellspacing="0" cellpadding="1">
        <tr>
          <td><span class="piccolo">Su questo sito (specificare la cartella)</span></td>
          <td><input name="FotoNome" type="text" id="FotoNome" size="40" />
            <span class="text-danger"> .jpg</span></td>
        </tr>
        <tr>
          <td><span class="piccolo">Sito esterno(URL completa) </span></td>
          <td><input name="FotoUrl" type="text" id="FotoUrl" size="40" /></td>
        </tr>
      </table>
      <% End If 'AdvUploadFoto%></td>
  </tr>
</table></td>
</tr>
</form>
                  <% 
		End If	'arrFoto(9,i_foto)= i_gruppo
	Next 'TotFoto
	%>
                </table>
              </div>
              <!--panel-->
              <% End If 'TotFoto %>
            </div>
            <!--i_gruppo-->
            <% Next 'NewsSliderGruppiMax %>
            <% End If 'NewsSlideFotoMax>0 %>
            <div class="clear"></div>
          </div>
          <!-- tabs --> 
          
          <!--Finestra modal gallery-->
          <div class="modal fade" id="image-gallery" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
            <div class="modal-dialog">
              <div class="modal-content">
                <div class="modal-header">
                  <h4 class="modal-title" id="image-gallery-title"></h4>
                   <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="<%= btnChiudi %>"></button>
                </div>
                <div class="modal-body">
                  <div class="text-center"><img id="image-gallery-image" class="img-fluid" style="margin:0 auto;" src=""></div>
                  <div class="text-center" id="image-gallery-caption"></div>
                </div>
                <div class="modal-footer">
                  <div class="text-center">
                    <button type="button" class="btn btn-sm btn-secondary" id="show-previous-image"><i class="bi bi-chevron-left"></i></button>

                    <button type="button" id="show-next-image" class="btn btn-sm btn-secondary"><i class="bi bi-chevron-right"></i></button>
                  </div>
                </div>
              </div>
            </div>
          </div>
          <!--modal - fine-->
          <% End If 'TotFoto %>
          <% End If 'PageID>0 %>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" --><!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --> 
<script src="/js/jquery-util/jquery.preimage.js"></script> 
<script>
  $(document).ready(function() {  
	//Anteprima upload
	$('.filestyle').preimage();
  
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
</script> 
<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
