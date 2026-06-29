<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then	'vedi aspheader.asp
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = FixNumInt(request("ModuloID"), 2)
bcliv2 = etiGallery
TitoloPagina = etiCropImage

FUNCTION FncButtonClass(firstVal, secondVal)
	'*** selezione menu di navigazione
	If firstVal<>"" AND secondVal<>"" Then
		IF cSTR(lcase(firstVal)) = cSTR(lcase(secondVal)) THEN
			FncButtonClass = "btn btn-warning"
		ELSE
			FncButtonClass = "btn btn-info text-white"
		END IF
	End If
END FUNCTION

Dim FotoID, SchedaID
Dim Titolo, FotoIco
Dim NomeCampoTit, NomeCampoImg
Dim CropW, CropH, CropX, CropY
Dim CropSize, bolNotFound
Dim FotoGruppoSel, NomeFotoGruppo
Dim SQL, rs
Dim ProgressiveJpeg', FileSize

Dim SliderSize, SliderW, SliderH
Dim FotoOrig, FotoOrigW, FotoOrigH	
Dim FotoDest, FotoDestW, FotoDestH	
Dim FotoNome
Dim PercImgDest, PercImgOrig, NomeImgTmp
Dim FotoOrigFull, FotoDestFull
Dim FotoActualW, FotoActualH
Dim objFS
Dim TabSel
Dim Paramback
Dim i

Tabsel = 4
bolNotFound = False

SchedaID = FixNumInt(Request("SchedaID"),0)
FotoID = FixNumInt(Request("FotoID"),0)
CropSize = FixNumInt(request("CropSize"),1)
FotoGruppoSel = FixNumInt(Request("FotoGruppoSel"),1)
If FotoGruppoSel>0 Then 
	NomeFotoGruppo = eval("opzStoreSliderEti" & FotoGruppoSel)
End If

'If CropSize>=10 Then Tabsel = 4

SliderSize = eval("opzStoreSliderSize" & FotoGruppoSel)
SliderW = eval("Slider"& SliderSize & "W")
SliderH = eval("Slider"& SliderSize & "H") 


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
	ParamBack = ParamPagina(Request.QueryString, "SchedaID")
	ParamBack = ParamPagina(ParamBack, "FotoID")
	ParamBack = ParamPagina(ParamBack, "ModuloID")
	ParamBack = ParamPagina(ParamBack, "UploadID")
	ParamBack = ParamPagina(ParamBack, "BannerID")
	ParamBack = ParamPagina(ParamBack, "CropSize")
	ParamBack = ParamPagina(ParamBack, "FotoGruppoSel")
	ParamBack = ParamPagina(ParamBack, "FotoGruppo")
	ParamBack = ParamPagina(ParamBack, "t")
	ParamBack = ParamPagina(ParamBack, "carta")
End If

'Origine immagine "base"
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

'''*** Icone: box evidenza e anteprima
If FotoGruppoSel=0 AND FotoID=0 Then	
'If CropSize<10 AND FotoID=0 Then		
	 SQL = "SELECT SchFoto, SchNome"& LangAreaPred &" FROM CatSchede WHERE SchedaID=" & SchedaID
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly

	If Not rs.EOF Then
		FotoOrig = rs("SchFoto")
		NomeCampoTit = rs("SchNome" & LangAreaPred)
		TitoloPagina = NomeCampoTit
	Else
		bolNotFound = True
	End If
	rs.close
End If

If CropSize>=10 OR bolNotFound = True OR FotoID<>0 Then
	SQL = "SELECT Foto, FotoM, FotoT"& LangAreaPred &", SchNome"& suffix(LangPred)&" FROM FotoExtra LEFT JOIN CatSchede ON FotoExtra.SchedaID=CatSchede.SchedaID"
	If FotoID<>0 Then
		SQL = SQL & " WHERE FotoExtraID=" & FotoID
	Else
		SQL = SQL & " WHERE FotoExtra.SchedaID=" & SchedaID
	End If
'	Response.Write(SQL)
'	Response.End
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If Not rs.EOF Then
		FotoOrig = rs("Foto")
		NomeCampoTit = rs("FotoT" & LangAreaPred)
		TitoloPagina = rs("SchNome" & suffix(LangPred))	
	Else
		bolNotFound = True
	End If
	rs.close
End If
Set rs = Nothing
ConnectionChiudi()
'Response.Write(SQL & "<br>")
'Response.Write(FotoOrig & " FotoOrig<br>")



If FotoOrig<>"" AND NOt IsNull(FotoOrig) Then
  PercImgOrig = eSImgPerc & "orig/"
  PercImgDest = eSImgPerc
  
  NomeImgTmp = replace(FotoOrig,"_m.",".")
  NomeImgTmp = FotoOrig
  If bolEsisteImg(PercImgOrig & NomeImgTmp) = False Then
  	NomeImgTmp = replace(NomeImgTmp,".","_z.")
	PercImgOrig = eSImgPerc & "zoom/"
  End If

  If bolEsisteImg(PercImgOrig & NomeImgTmp)=True Then	'verifico se posso partire dallo zoom
	FotoOrig = NomeImgTmp
  Else		'provo immagine intermedia
	PercImgOrig = eSImgPerc 
	NomeImgTmp = replace(FotoOrig,"_m.",".")
	If bolEsisteImg(PercImgOrig & NomeImgTmp)=True Then	'immagine intermedia
		FotoOrig = NomeImgTmp
		PercImgOrig = eSImgPerc 
	Else
		bolNotFound = True
	End If
  End If		'immagine intermedia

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

  
SELECT CASE CropSize
  CASE 1	'icona standard	
  PercImgDest = eSImgPerc & "min/"
  FotoDestW = BoxIcoW
  FotoDestH = BoxIcoH
  
  CASE 2	'icona quadrata		
  PercImgDest = eSImgPerc & "square/"
  FotoDestW = BoxIcoSquareW
  FotoDestH = BoxIcoSquareH
  
  CASE 3	'icona 16:9		
  PercImgDest = eSImgPerc & "rect/"
  FotoDestW = BoxIcoRectW
  FotoDestH = BoxIcoRectH
  
  CASE 4	'thumbnail	
  PercImgDest = PercImgDest & "thumb/"
  FotoDestW = BoxIcoThumbW
  FotoDestH = BoxIcoThumbH
  
  CASE 5	'icona verticale	- da finire
  PercImgDest = PercImgDest & "vert/"
  FotoDestW = BoxIcoH
  FotoDestH = BoxIcoW
  
  CASE 10		'Photo Gallery
  PercImgDest = eSImgPerc
  FotoDestW = SliderW
  FotoDestH = SliderH
  
  Case 30, 35, 99		'slider/animazione top - Boxed, Full, custom
  PercImgDest = "/easyUp/eBanner/"
  FotoDestW = SliderW
  FotoDestH = SliderH

  
'  Case 90		'zoom
'  PercImgDest = eSImgPerc & "zoom/"
'  FotoDestW = MaxZoomW
'  FotoDestH = MaxZoomH
  
'  CASE Else		'icona standard
'  PercImgDest = eSIcoPerc
'  FotoDestW = BoxIcoW
'  FotoDestH = BoxIcoH
END SELECT

If Request("FotoGruppoSel") = "9" Then
	backpage = "/easyPages/AccordionMod.asp?SchedaID=" & SchedaID & ParamBack 
Else
	backpage = "/easyStore/Foto/FotoMod.asp?SchedaID=" & SchedaID &  ParamBack & "&t=" & time()
End If
'Response.Write(SQL & "<br>")
'Response.Write(eSImgPerc & "///" & NomeCampoImg & "<br>")
'Response.Write(NomeCampoTit & "<br>")
'Response.Write(SQL)
'Response.End

'*** TEST !!!!!!!!!!!!
'FotoOrig = "/test01/jcrop/demos/demo_files/flowers.jpg"
''***Proprieta Immagine
If bolNotFound=False Then FileParam Server.MapPath(PercImgOrig&FotoOrig),0

FileParam Server.MapPath(PercImgDest & FotoDest), 0 	
FotoActualW = FotoW
FotoActualH = FotoH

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
        <%
If Request("bolCrop")="1" Then 
	If CropSize<10 Then 		' icone Box/Anteprima
		FotoDest = replace(FotoOrig,"_z.",".")	
		FotoDest = replace(FotoDest,".","_m.")	
	Else
		FotoDest = replace(FotoOrig,"_z.",".")	
	End If
	FotoOrigFull = PercImgOrig & FotoOrig
	FotoDestFull = PercImgDest & FotoDest
	
'	Response.Write(FotoOrigFull& "***********FotoOrig<br>")
'  	Response.Write(FotoDestFull& "***********FotoDest<br>")
'  	Response.Write(Cropsize& "***********Cropsize<br>")
'	Response.End
	
	'***Ritaglia immagine 
	FileRedimXY FotoOrigFull, FotoDestFull, CropW, CropH, CropX, CropY
	If CropSize = 2 Then 'immagine quadrata ---> thumb
	  FotoOrigFull = Server.MapPath(FotoDestFull)
	  FotoDestFull = Server.MapPath(replace(FotoDestFull,"/square/", "/thumb/"))

	  Set objFS = Server.CreateObject("Scripting.FileSystemObject")
	  If bolEsisteImg(FotoDestFull) Then objFs.DeleteFile FotoDestFull
	  objFs.CopyFile FotoOrigFull, FotoDestFull
	  FileRedim  FotoDestFull, BoxIcoThumbW, BoxIcoThumbH, 0, 0  
	  Set objFS = Nothing
	End If
	'*** Aggiorna database
	'*** ATTENZIONE!! Completare procedura per lo zoom (occorre salvare foto originale)	
	If CropSize>=10 Then	
		ConnectionApri()
		If CropSize=10 Then	
			SQL = "UPDATE FotoExtra SET FotoW=" & FotoDestW & ", FotoH=" & FotoDestH  & " WHERE FotoExtraID="& FotoID
		ElseIf CropSize=90 Then	
			SQL = "UPDATE FotoExtra SET FotoZoomW=" & FotoDestW & ", FotoZoomH=" & FotoDestH  & " WHERE FotoExtraID="& FotoID
		End If	'CropSize<10
		Connection.Execute SQL   
		ConnectionChiudi()
	End If
'	Response.Redirect backpage
'	Response.Write(SQL & "<br>")  
'  	Response.Write(FotoOrigFull& "***********FotoOrig<br>")
'  	Response.Write(FotoDestFull& "***********FotoDest<br>")
'  	Response.Write(Cropsize& "***********Cropsize<br>")
'  	Response.Write(CropW& "//" & CropH & "***********FotoDestW<br>")
'  	Response.Write(CropX& "//" & CropY & "***********FotoDestH<br>")
%>
        
        <!--<img src="<%'= FotoOrigFull %>" /> <img src="<%'= FotoDestFull %>" />-->
        <% End If 'BolCrop %>
        <% If bolNotFound = True Then %>
        <div class="alert alert-danger">
          <p>Si è verificato un errore: nessuna immagine trovata</p>
        </div>
        <% Else %>
        <div class="panel panel-default mb-3">
          <div class="panel-body">
            <div class="row">
              <div class="col-sm-6 text-center">
                <h4>Ritaglio attuale</h4>
                <a href="<%= PercImgDest %><%= FotoDest %>" target="_blank"><img src="<%= PercImgDest %><%= FotoDest %>" class="img-fluid img-thumbnail" style="margin:0 auto; max-height:200px;"></a>
                <p class="info">N.B. questa immagine rispetta le proporzioni reali ma è mostrata in dimensioni ridotte per adattarsi all'area di lavoro</p>
              </div>
              <div class="col-sm-6">
                <h4>Informazioni immagine </h4>
                <p>Ogni immagine del sito dispone  della possibilità di essere visualizzata con ritagli diversi a seconda della posizione in cui è richiamata: puoi modificare i ritagli effettuati automaticamente per adattarli alle tue preferenze. </p>
                <ul class="elenco">
                  <li>file salvato sul server:&nbsp;&nbsp;<a href="<%= PercImgOrig & FotoOrig %>" target="_blank"><strong><%= FotoOrig %></strong>&nbsp;&nbsp;&nbsp;(<strong>&nbsp;<%= FotoOrigW %>&nbsp;&nbsp;</strong>x&nbsp;<strong><%= FotoOrigH %></strong> px&nbsp;)</a></li>
                  <li>ritaglio attuale:&nbsp;<a href="<%= PercImgDest & FotoDest %>" target="_blank"><strong><%= FotoDest %></strong>&nbsp;(&nbsp;<strong><%= FotoActualW %></strong>&nbsp;x&nbsp;<strong><%= FotoActualH %></strong>&nbsp;px&nbsp;)</a></li>
               
                <% If (FotoActualW>= FotoDestW AND FotoActualH>= FotoDestH ) Then %>
                 <li>
                <div class="bg-success bg-opacity-10 p-2">
                  <span class="float-start"><i class="bi bi-hand-thumbs-up-fill text-success"></i></span>
                  &nbsp;Dimensioni previste dal layout: <strong>&nbsp;<% If CropSize=5 Then %><%= FotoDestW %>&nbsp;x&nbsp;<%= FotoDestH %><% Else %>
                  <%= FotoDestW %>&nbsp;x&nbsp;<%= FotoDestH %><% End If %>
                  </strong> px:<strong> il ritaglio attuale ha dimensioni sufficienti</strong>
                  </div></li>
                <% Else %>
                <li>
                <div class="bg-danger bg-opacity-10 p-2">
                 <span class="float-start"><i class="bi bi-hand-thumbs-down-fill bi-lg text-danger"></i></span>
                  &nbsp;Dimensioni previste dal layout: <strong>&nbsp;<%= FotoDestW %>&nbsp;x&nbsp;<%= FotoDestH %></strong> px: <strong>il ritaglio attuale non ha dimensioni sufficienti.</strong> </div>
                  <p>Puoi usare <a href="/easyAdmin/media/FotoAggiungiCarta.asp?ModuloID=2&SchedaID=<%= SchedaID %>&FotoID=<%= FotoID %>&CropSize=<%= CropSize %>" class="btn btn-sm btn-outline-secondary">Aggiungi carta</a> per portarlo alle dimensioni necessarie oppure ritagliare un area dell'immagine (la dimensione aumenterà ma la qualità potrebbe deteriorarsi)</p>
                  </strong></li>
                <% End If %>
                </ul>
              </div>
            </div>
            <!--row--> </div>
          <!--panel-body--> 
          
        </div>
        <!--panel-->
        <div class="text-center">
          <button type="button" class="<%= FncButtonClass(CropSize,1) %>" onClick="window.location.href='<%= ThisPage %>?SchedaID=<%= SchedaID %>&FotoID=<%= FotoID %>&CropSize=1&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"><%= etiIcoBase %></button>
          &nbsp;&nbsp;&nbsp;&nbsp;
          <button type="button" class="<%= FncButtonClass(CropSize,2) %>" onClick="window.location.href='<%= ThisPage %>?SchedaID=<%= SchedaID %>&FotoID=<%= FotoID %>&CropSize=2&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"><%= etiIcoSquare %></button>
          &nbsp;&nbsp;&nbsp;&nbsp;
          <button type="button" class="<%= FncButtonClass(CropSize,3) %>" onClick="window.location.href='<%= ThisPage %>?SchedaID=<%= SchedaID %>&FotoID=<%= FotoID %>&CropSize=3&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"><%= etiIcoRect %></button>
          &nbsp;&nbsp;&nbsp;&nbsp;
          <button type="button" class="<%= FncButtonClass(CropSize,5) %>" onClick="window.location.href='<%= ThisPage %>?SchedaID=<%= SchedaID %>&FotoID=<%= FotoID %>&CropSize=5&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'"> <%= etiIcoVert %> </button>
          &nbsp;&nbsp;&nbsp;&nbsp;
          <button type="button" class="<%= FncButtonClass(CropSize,10) %>" onClick="window.location.href='<%= ThisPage %>?SchedaID=<%= SchedaID %>&FotoID=<%= FotoID %>&CropSize=10&FotoGruppoSel=<%= FotoGruppoSel %><%= paramback %>'" ><%= etiImmagine %>&nbsp;<%= NomeFotoGruppo %></button>
  
        </div>
        <div id="wrap-pane" class="clearfix">
          <div id="orig-pane"><img src="<%= PercImgOrig %><%= FotoOrig %>" id="target" alt="immagine originale" title="immagine originale" /></div>
          <div id="preview-pane">
            <div class="preview-container"><img src="<%= PercImgOrig %><%= FotoOrig %>" class="jcrop-preview" alt="<%= etiAnteprima %>" title="<%= etiAnteprima %>" /></div>
          </div>
        </div>
        <!--wrap-pane-->
        <div class="text-center"><br>
          <form action="<%= ThisPage %>" method="post" onSubmit="return checkCoords();">
            <input type="hidden" name="SchedaID" id="SchedaID" value="<%= SchedaID %>" />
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
            <button type="button" onclick="goToURL('parent','/easyAdmin/media/FotoAggiungiCarta.asp?ModuloID=2&SchedaID=<%= SchedaID %>&FotoID=<%= FotoID %>&CropSize=<%= CropSize %>');return false;" class=" btn btn-secondary"><%= etiResizeCanvas %></button>
            &nbsp;&nbsp;&nbsp;&nbsp;
            <button type="submit" class=" btn btn-primary"><%= etiCropImage %></button>
          </form>
        </div>
        <% End If 'bolNotFound = True %>
      </div>
      <!-- // tab-content --> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" --><!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!--#include virtual="/easyAdmin/media/Jcrop_inc.asp"--><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
