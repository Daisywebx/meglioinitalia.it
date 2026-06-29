<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<%
'*** REV SILVIA 2019-02-11
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/easyAdmin/dashboard/index.asp"
End If 

ModuloID = FixNumInt(Request("ModuloID"),1)
bcliv2 = etiGallery
TitoloPagina = etiCropImage

FUNCTION FncButtonClass(firstVal, secondVal)
	'*** selezione menu di navigazione
	If firstVal<>"" AND secondVal<>"" Then
		IF cSTR(lcase(firstVal)) = cSTR(lcase(secondVal)) THEN
			FncButtonClass = "btn btn-sm btn-warning"
		ELSE
			FncButtonClass = "btn btn-sm btn-info"
		END IF
	End If
END FUNCTION

Dim FotoID, BannerID
Dim Titolo
Dim NomeCampoTit, NomeCampoImg
Dim CropW, CropH, CropX, CropY
Dim CropSize, bolNotFound, bolCropCustom
Dim FotoGruppoSel, NomeFotoGruppo
Dim SQL, rs
Dim ProgressiveJpeg', FileSize
Dim FotoDestW, FotoDestH, RapportoFotoDest
Dim FotoActualW, FotoActualH
Dim FotoOrig, FotoOrigW, FotoOrigH
Dim PercImgDest, PercImgOrig, NomeImgTmp
Dim FotoNome, FotoDest
Dim FotoOrigFull, FotoDestFull
Dim SliderSize, SliderW, SliderH
Dim objFS
Dim TabSel
Dim Paramback, strLink
Dim ReturnPage
Dim i

TabSel = 4
bolNotFound = False

PageID = FixNumInt(Request("PageID"),0)
If PageID=0 Then PageID = FixNumInt(Request("UploadID"),0)
FotoID = FixNumInt(Request("FotoID"),0)
BannerID = FixNumInt(Request("BannerID"),0)
CropSize = FixNumInt(request("CropSize"),1)
FotoGruppoSel = FixNumInt(Request("FotoGruppoSel"),1)
If FotoID>0 AND BannerID = 0 AND FotoGruppoSel=0 AND CropSize=10 Then FotoGruppoSel = 1
If FotoGruppoSel>0 Then 
	NomeFotoGruppo = eval("opzNewsSliderEti" & FotoGruppoSel)
End If

If PageID = pagNewsHome AND CropSize>=30 Then ModuloID=102

If Request("bolCrop")="1" Then 
	Session.LCID = 1040		'ATTENZIONE: altre codifiche  interferiscono con la formaz. dei numeri
	Paramback = request("Paramback")
	PercImgDest = request("PercImgDest")
    PercImgOrig = request("PercImgOrig")
    FotoOrig = request("FotoOrig")
	CropW = FormatNumber(replace(Request("w"),".",","),0)	
	CropH = FormatNumber(replace(Request("h"),".",","),0)
	CropX = FormatNumber(replace(Request("x"),".",","),0)
	CropY = FormatNumber(replace(Request("y"),".",","),0)
Else
	ParamBack = ParamPagina(Request.QueryString, "PageID")
	ParamBack = ParamPagina(ParamBack, "ModuloID")
	ParamBack = ParamPagina(ParamBack, "UploadID")
	ParamBack = ParamPagina(ParamBack, "BannerID")
	ParamBack = ParamPagina(ParamBack, "CropSize")
	ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")
	ParamBack = ParamPagina(ParamBack, "FotoGruppo")
	ParamBack = ParamPagina(ParamBack, "FotoID")
  ParamBack = ParamPagina(ParamBack, "carta")
	ParamBack = ParamPagina(ParamBack, "t")
End If


ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
'*** Verifica se esistono ritagli non standard (custom)
bolCropCustom = False
If BannerID>0 Then
  SQL = "SELECT TblBanner.BannerNome, BannerTipo, BannerW, BannerH"
  SQL = SQL & " FROM TblBanner"
  SQL = SQL & " WHERE tblBanner.BannerID=" & BannerID
  rs.Open SQL, connection, adOpenStatic, adLockReadOnly
  If not rs.EOF Then
	SliderW = rs("BannerW")
	SliderH = rs("BannerH")
  End If
  rs.close
  bolCropCustom = True
'  Response.Write(SliderW & "//" & SliderH & "<br>")
'  Response.Write(SliderFullTopW & "//" & SliderFullTopH & "<br>")
'  Response.Write(SliderBoxedH & "//" & SliderFullTopH & "<br>")
  If SliderW = SliderFullTopW AND SliderH = SliderFullTopH Then bolCropCustom = False
  If SliderW = SliderBoxedW AND SliderH = SliderBoxedH Then bolCropCustom = False
End If

'*** Dimensioni standard
If ModuloID = 102 OR BannerID>0 Then			'Gestione Slider Header
  If bolCropCustom = False Then
	If CropSize = 35 Then
	  SliderW = SliderFullTopW
	  SliderH = SliderFullTopH
	Else
	  SliderW = SliderBoxedW
	  SliderH = SliderBoxedH
	End If
  End If	'bolCropCustom
  strLink = "ModuloID="& ModuloID &"&BannerID="& BannerID &"&FotoID="& FotoID & "&CropSize="
  If PageID>0 Then strLink =  "PageID="& PageID & strLink
  ReturnPage = ThisPage & "?" & strLink & CropSize& "&FotoGruppoSel=" & FotoGruppoSel
Else
  SliderSize = eval("opzNewsSliderSize" & FotoGruppoSel)
  If FotoGruppoSel = 0 Then SliderSize =  eval("opzNewsSliderSize1")
  SliderW = eval("Slider"& SliderSize & "W")
  SliderH = eval("Slider"& SliderSize & "H")
  strLink = "&ModuloID="& ModuloID & "&FotoID="& FotoID & "&CropSize=" 
  If PageID>0 Then strLink =  "PageID="& PageID & strLink
  ReturnPage = ThisPage & "?" & strLink & CropSize & "&FotoGruppoSel=" & FotoGruppoSel
End If

'Response.Write(PageID & "<br>")
'Response.Write(strLink& "<br>")
'Response.End

'*** Backpage
If (ModuloID = 102 OR BannerID>0) AND PageID=0 Then			'Gestione Slider Header
	backpage = "/easyAdmin/animazioni/BannerMod.asp?BannerID="& BannerID
Else
  If FotoGruppoSel=0 Then		'icona pagina
	TabSel = 3
	backpage = "/easyPages/DatiMod.asp?PageID=" & PageID &  ParamBack & "&t=" & time()
  ElseIf CropSize=30 OR PageID=pagNewsHome Then		'CoverHome
	  TabSel = 4
	  backpage = "/easyPages/Foto/CoverMod.asp?PageID=" & PageID &  ParamBack & "&t=" & time()
  Else
	  Tabsel = 4
	  backpage = "/easyPages/Foto/FotoMod.asp?PageID=" & PageID & "&FotoGruppoSel=" & FotoGruppoSel &  ParamBack & "&t=" & time()
  End If
End If

'''*** Icone: box evidenza e anteprima Pages
If CropSize<10 AND FotoID=0 Then		
	SQL = "SELECT Foto1, Titolo"& LangAreaPred &" FROM Pages LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID WHERE Pages.PageID=" & PageID
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If Not rs.EOF Then
		FotoOrig = rs("Foto1")
		NomeCampoTit = rs("Titolo" & LangAreaPred)
		If NomeCampoTit = "" Then NomeCampoTit = rs("Foto1")
		TitoloPagina = TitoloPagina & ": " & NomeCampoTit
	Else
		bolNotFound = True
	End If
	rs.close
End If

If CropSize>=10 OR bolNotFound = True OR FotoID<>0 Then
	SQL = "SELECT Pages.Foto1, Foto, Fotom, FotoT"& LangAreaPred &", Titolo"& suffix(1)
	If FotoID<>0 Then
		SQL = SQL & " FROM (FotoExtra LEFT JOIN Pages ON FotoExtra.PageID=Pages.PageID) LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID"
		SQL = SQL & " WHERE FotoExtraID=" & FotoID
	Else
		SQL = SQL & " FROM (Pages LEFT JOIN FotoExtra ON Pages.PageID=FotoExtra.PageID) LEFT JOIN PagesLang ON Pages.PageID=PagesLang.PageID"
		SQL = SQL & " WHERE Pages.PageID=" & PageID
	End If
'	Response.Write(SQL & "<br>")
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If Not rs.EOF Then
		FotoOrig = rs("Foto")
		If FotoID=0 AND FotoGruppoSel=0 Then FotoOrig = rs("Foto1")
		NomeCampoTit = rs("FotoT" & LangAreaPred)
		If NomeCampoTit = "" Then NomeCampoTit = rs("Titolo" & suffix(1))	
		TitoloPagina = TitoloPagina & ": " & NomeCampoTit
		bolNotFound = False
	Else
		bolNotFound = True
	End If
	rs.close
End If
Set rs = Nothing
ConnectionChiudi()
'
'Response.Write(SQL & "<br>")
'Response.Write(FotoOrig & " FotoOrig<br>")
'Response.End
If FotoOrig<>"" AND NOt IsNull(FotoOrig) Then
  If ModuloID = 102 OR BannerID > 0 Then
  	PercImgOrig = "/easyUp/eBanner/orig/"
	  PercImgDest = "/easyUp/eBanner/"
  Else
  	PercImgOrig = eNImgPerc & "orig/"
	  PercImgDest = eNImgPerc
  End If

  NomeImgTmp = FotoOrig     'replace(FotoOrig,"_m.",".")
  If ModuloID<>102 AND BannerID = 0 AND bolEsisteImg(PercImgOrig & NomeImgTmp) = False Then
  	NomeImgTmp = replace(NomeImgTmp,".","_z.")
	PercImgOrig = eNImgPerc & "zoom/"
	PercImgDest = eNImgPerc
  End If

  If bolEsisteImg(PercImgOrig & NomeImgTmp)=True Then	'verifico se posso partire dallo zoom
	FotoOrig = NomeImgTmp
  Else		'provo immagine intermedia
	If ModuloID = 102 OR BannerID>0 Then
	  	PercImgOrig = "/easyUp/eBanner/"
	Else
		PercImgOrig = eNImgPerc 
	End If
	NomeImgTmp = replace(FotoOrig,"_m.",".")
	If bolEsisteImg(PercImgOrig & NomeImgTmp)=True Then	'immagine intermedia
		FotoOrig = NomeImgTmp
	Else
		bolNotFound = True
	End If
  End If		'immagine intermedia
  '*** Dimensioni file originale
  'Response.Write(PercImgOrig & FotoOrig & "**229*")
  'Response.End
  FileParam Server.MapPath(PercImgOrig & FotoOrig), 0 	
  FotoOrigW = FotoW
  FotoOrigH = FotoH

  FotoDest = replace(FotoOrig,"_z.",".")
  FotoNome = replace(FotoOrig,"_z.",".")  
  If CropSize<10 Then 		' icone Box/Anteprima
	  FotoDest = replace(FotoDest,".","_m.")	
  End If 
Else
	bolNotFound = True
End If		'FotoOrig<>""

'*** definisce le dimensioni del ritaglio
SELECT CASE CropSize
  CASE 1	'icona standard	
  PercImgDest = PercImgDest & "min/"
  FotoDestW = BoxIcoW
  FotoDestH = BoxIcoH
  
  CASE 2	'icona quadrata		
  PercImgDest = PercImgDest & "square/"
  FotoDestW = BoxIcoSquareW
  FotoDestH = BoxIcoSquareH
  
  CASE 3	'icona rettangolare		
  PercImgDest = PercImgDest & "rect/"
  FotoDestW = BoxIcoRectW
  FotoDestH = BoxIcoRectH
  
  CASE 4	'thumbnail	
  PercImgDest = PercImgDest & "thumb/"
  FotoDestW = BoxIcoThumbW
  FotoDestH = BoxIcoThumbH
  
  CASE 5	'icona verticale	
  PercImgDest = PercImgDest & "vert/"
  FotoDestW = BoxIcoH
  FotoDestH = BoxIcoW
  
  CASE 10		'Photo Gallery
  FotoDestW = SliderW  
  FotoDestH = SliderH

  Case 15   'Mezza pagina
  PercImgDest = PercImgDest & "big/"
  FotoDestW = SliderSbPageW  
  FotoDestH = SliderSbPageH
  
  Case 30, 35, 99		'slider/animazione top - Boxed, Full, custom
  If ModuloID = 102 OR BannerID>0 Then	PercImgDest = "/easyUp/eBanner/"
  FotoDestW = SliderW
  FotoDestH = SliderH
  
'  CASE Else		'icona standard
'  PercImgDest = eNIcoPerc
'  FotoDestW = BoxIcoW
'  FotoDestH = BoxIcoH
'  backpage = "/easyPages/DatiMod.asp?PageID=" & PageID &  ParamBack & "&t=" & time()
END SELECT
'Response.Write(CropSize & "*********<br>")
'Response.Write(FotoDestW & "//" & FotoDestH &"*********<br>")
'Response.End
'Response.Write(FotoGruppoSel & "*****FotoGruppoSel**********")
'RapportoFotoDest = FotoDestW\FotoDestH
'Response.Write(SQL & "<br>")
'Response.Write(eNImgPerc & "///" & NomeCampoImg & "<br>")
'Response.Write(NomeCampoTit & "<br>")
'Response.Write(SQL)
'Response.End

'*** TEST !!!!!!!!!!!!
'FotoOrig = "/test01/jcrop/demos/demo_files/flowers.jpg"
''***Proprieta Immagine
If bolNotFound = False Then FileParam Server.MapPath(PercImgOrig & FotoOrig),0
If bolEsisteImg(PercImgDest & FotoDest)=True Then 
  FileParam Server.MapPath(PercImgDest & FotoDest), 0 	
  FotoActualW = FotoW
  FotoActualH = FotoH
End If
If bolNotFound = True Then errore = errore + 1
pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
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
<!--#include virtual="/easyAdmin/media/JcropCSS_inc.asp"-->
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" --> 
      <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
      <div class="tab-content">
        <div class="text-right mb-3"><a href="<%= backpage %>" class="btn btn-info"><i class="fas fa-arrow-left" aria-hidden="true"></i> &nbsp; <%= btnBack %></a></div>
 <%
If errore>0 Then
    Response.Write( "<div class=""jumbotron text-center"">" )
    Response.Write(  "Siamo spiacenti, si è verificato un errore o l'immagine <strong>"& PercImgOrig & FotoOrig &"</strong> non è disponibile" )
    Response.Write( "</div>" )
Else  'errore = 0
  If Request("bolCrop")="1" Then 
    FotoDestFull = PercImgDest & FotoDest
    FotoOrigFull = PercImgOrig & FotoOrig
    
    '*** verifica esistenza cartella di destinazione
    SelectImgPerc(ModuloID)
    If Request.Cookies("CheckImgPercNews")<>"1" Then
      Set objFS = Server.CreateObject("Scripting.FileSystemObject")
      CheckImgPerc()
      
      Response.Cookies("CheckImgPercNews") = "1"
    End If

    '***Ritaglia immagine 
    FileRedimXY FotoOrigFull, FotoDestFull, CropW, CropH, CropX, CropY
    If CropSize = 2 Then 'immagine quadrata ---> thumb
      FotoOrigFull = Server.MapPath(FotoDestFull)
      FotoDestFull = Server.MapPath(replace(FotoDestFull,"/square/", "/thumb/"))

      Set objFS = Server.CreateObject("Scripting.FileSystemObject")
      If bolesisteImg(FotoDestFull) AND bolesisteImg(FotoOrigFull) Then objFs.DeleteFile FotoDestFull
      objFs.CopyFile FotoOrigFull, FotoDestFull
      FileRedim  FotoDestFull, BoxIcoThumbW, BoxIcoThumbH, 0, 0  
      Set objFS = Nothing
    End If
    '***Aggiorna database
    ConnectionApri()
    If FotoID=0 Then
      SQL = "UPDATE Pages SET Foto1='" & FotoNome & "', Foto1Crop=0 WHERE PageID="& PageID
      Connection.Execute SQL 
    Else	'ATTENZIONE!! vale solo per foto intermedia. Manca procedura per lo zoom
      If CropSize>=10 Then
      SQL = "UPDATE FotoExtra SET FotoW=" & FotoDestW & ", FotoH=" & FotoDestH  & " WHERE FotoExtraID="& FotoID
      Connection.Execute SQL   
      End If
    End If	'CropSize<10
    ConnectionChiudi()
    
    'Response.Write(ReturnPage)
    
    If err=0 Then Response.Redirect ReturnPage
    'Response.Write(SQL & "<br>")  
  '  	Response.Write(FotoOrigFull& "***********FotoOrig<br>")
  '  	Response.Write(FotoDestFull& "***********FotoDest<br>")
  '  	Response.Write(Cropsize& "***********Cropsize<br>")
  '  	Response.Write(CropW& "//" & CropH & "***********FotoDestW<br>")
  '  	Response.Write(CropX& "//" & CropY & "***********FotoDestH<br>")
  %>
          
          <!--<img src="<%= FotoOrigFull %>" />--> <!--<img src="<%= FotoDestFull %>" />-->
          <% Else 'BolCrop %>
          <% If bolNotFound = True Then %>
          <div class="alert alert-danger text-center"><%=  %>
            <p>Si è verificato un errore: nessuna immagine trovata</p>
          </div>
          <% Else %>
          <div class="panel panel-default mb-3">

            <div class="panel-body">
              <div class="row">
                <div class="col-sm-6 text-center"><h4>Ritaglio attuale</h4> <a href="<%= PercImgDest %><%= FotoDest %>" target="_blank"><img src="<%= PercImgDest %><%= FotoDest %>" class="img-fluid img-thumbnail" style="margin:0 auto; max-height:200px;"></a>
                  <p class="info">N.B. questa immagine rispetta le proporzioni reali ma è mostrata in dimensioni ridotte per adattarsi all'area di lavoro</p>
                </div>
                <div class="col-sm-6">
                  <h4>Informazioni immagine </h4>
                  <p>Ogni immagine del sito dispone  della possibilità di essere visualizzata con ritagli diversi a seconda della posizione in cui è richiamata: puoi modificare i ritagli effettuati automaticamente per adattarli alle tue preferenze. </p>
                  <ul>
                    <li>file salvato sul server:&nbsp;&nbsp;<a href="<%= PercImgOrig & FotoOrig %>" target="_blank"><strong><%= FotoOrig %></strong>&nbsp;&nbsp;&nbsp;(<strong>&nbsp;<%= FotoOrigW %>&nbsp;&nbsp;</strong>x&nbsp;<strong><%= FotoOrigH %></strong> px&nbsp;)</a></li>
                    <li>ritaglio attuale:&nbsp;<a href="<%= PercImgDest & FotoDest %>" target="_blank"><strong><%= FotoDest %></strong>&nbsp;(&nbsp;<strong><%= FotoActualW %></strong>&nbsp;x&nbsp;<strong><%= FotoActualH %></strong>&nbsp;px&nbsp;)</a></li>
                  </ul>
                  <% If (FotoActualW>= FotoDestW AND FotoActualH>= FotoDestH ) Then %>
                  <div class="confirm">
                    <p>
                    <div class="float-start"><i class="bi bi-hand-thumbs-up-fill bi-lg text-success"></i></div>
                    &nbsp;dimensioni previste dal layout: <strong>&nbsp;<%= FotoDestW %>&nbsp;x&nbsp;<%= FotoDestH %></strong> px:<strong> il ritaglio attuale ha dimensioni sufficienti
  </p>
                  </strong></div>
                  <% Else %>
                  <div class="alert alert-danger">
                    <p>
                    <div class="float-start"><i class="bi bi-hand-thumbs-down-fill bi-lg text-danger"></i></div>
                    &nbsp;dimensioni previste dal layout: <strong>&nbsp;<%= FotoDestW %>&nbsp;x&nbsp;<%= FotoDestH %></strong> px: 
                    <strong>il ritaglio attuale non ha dimensioni sufficienti oppure non ricopre completamente l'area di destinatione
  </p>
                  </strong></div>
                  <% End If %>
                </div>
              </div>
              <!--row--> </div>
            <!--panel-body--> 
            
          </div>
          <!--panel-->
          <div class="text-center mb-3">
            <% If ModuloID = 102 OR BannerID>0 Then %>
            <% If bolCropCustom = True Then 'Custom %>
            <button type="button" class="<%= FncButtonClass(CropSize,99) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>99<%= paramback %>'" >Custom - <%= SliderW %> x <%= SliderH %></button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <% End If 'CropSize=Custom %>
            <button type="button" class="<%= FncButtonClass(CropSize,35) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>35<%= paramback %>'" >Header Full Width</button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button type="button" class="<%= FncButtonClass(CropSize,30) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>30<%= paramback %>'" >Header Boxed</button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <% Else 'Ritaglio Slider (Pagina o scheda) %>
            <button type="button" class="<%= FncButtonClass(CropSize,10) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>10&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'" ><%= etiImmagine %>&nbsp;<%= NomeFotoGruppo %></button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <% End If %>
            <button type="button" class="<%= FncButtonClass(CropSize,15) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>15&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'" ><%= etiImgBig %></button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button type="button" class="<%= FncButtonClass(CropSize,1) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>1&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"> <%= etiIcoBase %> </button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button type="button" class="<%= FncButtonClass(CropSize,2) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>2&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"><%= etiIcoSquare %> </button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button type="button" class="<%= FncButtonClass(CropSize,3) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>3&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"> <%= etiIcoRect %> </button>
          <!--  &nbsp;&nbsp;&nbsp;&nbsp;
            <button type="button" class="<%= FncButtonClass(CropSize,4) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>4&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"> <%= etiIcoThumb %> </button>-->
            <% 'If TipoUtente=999 Then 'in preparazione%>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button type="button" class="<%= FncButtonClass(CropSize,5) %>" onClick="window.location.href='<%= ThisPage %>?<%= strLink %>5&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"> <%= etiIcoVert %> </button>
            <%' End If %>
          </div>
          <!--panel-->
          
          <div id="wrap-pane" class="clearfix">
            <div id="orig-pane"><img src="<%= PercImgOrig %><%= FotoOrig %>" id="target" alt="immagine originale" title="immagine originale" /></div>
            <div id="preview-pane">
              <div class="preview-container"><img src="<%= PercImgOrig %><%= FotoOrig %>?t" class="jcrop-preview" alt="<%= etiAnteprima %>" title="<%= etiAnteprima %>" /></div>
            </div>
          </div>
          <!--wrap-pane-->
          <div class="alert alert-warning">
            <p>N.B. l'immagine originale è salvata sul server del sito e non verrà modificata: tutte le operazioni di ritaglio e aumento carta avvengono su copie dell'originale. </p>
          </div>
          <div class="text-center">
            <form action="<%= ThisPage() %>" method="post" onSubmit="return checkCoords();">
              <input type="hidden" name="PageID" id="PageID" value="<%= PageID %>" />
              <input type="hidden" name="BannerID" id="BannerID" value="<%= BannerID %>" />
              <input type="hidden" name="ModuloID" id="ModuloID" value="<%= ModuloID %>" />
              <input type="hidden" name="FotoID" id="FotoID" value="<%= FotoID %>" />
              <input type="hidden" name="FotoGruppoSel" value="<%= FotoGruppoSel %>">
              <input type="hidden" name="PercImgDest" id="PercImgDest" value="<%= PercImgDest %>" />
              <input type="hidden" name="PercImgOrig" id="PercImgOrig" value="<%= PercImgOrig %>" />
              <input type="hidden" name="FotoOrig" id="FotoOrig" value="<%= FotoOrig %>" />
              <input type="hidden" name="Paramback" id="Paramback" value="<%= Paramback %>" />
              <input type="hidden" name="bolCrop" id="bolCrop" value="1" />
              <input type="hidden" name="CropSize" id="CropSize" value="<%= CropSize %>" />
              <input type="hidden" id="x" name="x" />
              <input type="hidden" id="y" name="y" />
              <input type="hidden" id="w" name="w" />
              <input type="hidden" id="h" name="h" />
              <br>
              <button type="button" onclick="goToURL('parent','/easyAdmin/media/FotoAggiungiCarta.asp?ModuloID=<%= ModuloID %>&PageID=<%= PageID %>&FotoID=<%= FotoID %>&CropSize=<%= CropSize %><%''= paramback %>');return false;" class=" btn btn-secondary"><%= etiResizeCanvas %></button>
              &nbsp;&nbsp;&nbsp;&nbsp;<button type="submit" class=" btn btn-primary"><%= etiCropImage %></button>
            </form>
          </div>
          <% End If 'bolNotFound = True %>
          <% End If 'Request("bolCrop") %>
        </div>
      <%
      End If    'errore = 0
      %>
      <!-- content --> 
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
<!--#include virtual="/easyAdmin/media/Jcrop_inc.asp"--><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
