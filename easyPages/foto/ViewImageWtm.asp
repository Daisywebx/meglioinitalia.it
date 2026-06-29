<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
'*** Aggiunge watermark, se richiesto, ritaglia l'immagine alle dimensioni impostate
'*** ottimizzazione marzo 2014 (ritaglia al centro, limita spazi bianchi)
Response.Expires = 0
Response.Buffer = true
Response.Clear

Dim FotoNome, FotoNomeFull
Dim objCSImage, objFS
Dim objCSImage2
Dim BGColor

Dim FotoOrigW, FotoOrigH
Dim FotoDestW, FotoDestH
Dim LatoTempW, LatoTempH
Dim x1, y1, x2, y2 
Dim FileTipo
Dim CoordX, CoordY
Dim arrTmp, totTmp
Dim AttivaWatermark

BGColor = BgIco
If ModuloID = 2 Then 
	AttivaWatermark = cnfStoreAttivaWatermark
Else
	AttivaWatermark = cnfNewsAttivaWatermark
End If

FotoNome = Fixtesto(Request("f"))
FotoDestW = FixNumInt(Request("w"),0)
FotoDestH = FixNumInt(Request("h"),0)

If FotoDestW=0 OR FotoDestH=0 Then
	If instr(FotoNome,"zoom")>0 OR instr(FotoNome,"_z.")>0 Then
	  FotoDestW = MaxZoomW
	  FotoDestH = MaxZoomH
	Else
	  FotoDestW = SliderBoxedW
	  FotoDestH = SliderBoxedH
	End If
End If
FotoDestW = cdbl(FotoDestW)
FotoDestH = cdbl(FotoDestH)

If AttivaWatermark = True Then
	'zoom
	If FotoDestW>WtmImage_zoom Then
		  WtmImage = WtmImage_zoom
		  Wtm_width = Wtm_width_zoom
		  Wtm_height = Wtm_height_zoom
	End If
	'icona
	If FotoDestW<Wtm_width Then
		  WtmImage = WtmImage_ico
		  Wtm_width = Wtm_width_ico
		  Wtm_height = Wtm_height_ico
	End If
	'verifica dimensioni minime
	If Wtm_width>FotoDestW Then FotoDestW = Wtm_width
	If Wtm_height>FotoDestH Then FotoDestH = Wtm_height
End If

If FotoNome="" OR IsNull(FotoNome) Then FotoNome = "/easyUp/nofoto.jpg"
If FotoNome<>"" AND Not IsNull(FotoNome) Then
	'rilevo estensione (considero lunghezze di 3/4 caratteri)
	arrTmp = split(FotoNome,".") 
	totTmp = Ubound(arrTmp)		'nel caso ci fossero più punti nel nome
	FileTipo = lcase(arrTmp(totTmp))
	SELECT CASE FileTipo
		CASE "bmp","jpg","jpe","jpeg","gif","png","tif","tiff","pcx","psd","wbm","wbmp", "pdf"
		errore = 0
		
		CASE Else
		'Response.write "<p class=""evidenza"">Formato non supportato</p>"
		'errore = errore + 1
		FotoNome = NoFoto
	END SELECT
	
	'*** Verifica se esiste l'immagine, se no nofoto
	If INSTR(lcase(FotoNome),"easyup")=0 Then FotoNome = eNImgPerc & FotoNome
	If bolEsisteImg(FotoNome)=False Then 
		FotoNome = NoFoto		
	End If
	
	If errore=0 Then
		FotoNomeFull = Server.MapPath(FotoNome)
		Set objCSImage = Server.CreateObject("csImageFile.Manage")
		objCSImage.ReadFile FotoNomeFull
		'*** verifica dimensioni
		FotoOrigW = objCSImage.Width
		FotoOrigH = objCSImage.Height
		If FotoOrigW<>FotoDestW OR FotoOrigH<>FotoDestH Then 
		  If FotoOrigW>FotoOrigH Then	'immagine originale orizzontale 
		  	'preservo lato corto per evitare aggiunte di spazi bianchi)
			LatoTempW = Round(((FotoDestW*FotoOrigH)/FotoDestH),0)
			LatoTempH = FotoOrigH
		  Else
			LatoTempW = FotoOrigW
			LatoTempH = Round(((FotoDestH*FotoOrigW)/FotoDestW),0)
		  End If	
		  'ritaglio
		  x1 = (FotoOrigW-LatoTempW)/2	
		  y1 = (FotoOrigH-LatoTempH)/2	
		  x2 = LatoTempW + x1
		  y2 = LatoTempH + y1
		  objCSImage.Crop x1, y1, x2, y2
		  '*****ATTENZIONE!!! 
		  '***** Forzo leggermende dimensioni per evitare "filini" bianchi intorno l'immagine
		  objCSImage.Resize FotoDestW, FotoDestH
		End If
		FotoW = objCSImage.Width
		FotoH = objCSImage.Height
		'*** Per portare l'immagine alle dimensioni prefissate
		Set objCSImage2 = Server.CreateObject("csImageFile.Manage")
		objCSImage2.NewImage FotoDestW, FotoDestH, BGColor
		CoordX = cint((FotoDestW-FotoW)\2)
		CoordY = cint((FotoDestH-FotoH)\2)
		objCSImage2.MergeBackHDC objCSImage.BMPHandle, CoordX, CoordY
		'applico il watermark
		If AttivaWatermark = True Then
		  CoordX = cint((FotoDestW-Wtm_width)\2)
		  CoordY = cint((FotoDestH-Wtm_height)\2)
		  If bolEsisteImg(WtmImage)=True Then
			  objCSImage2.MergeBack Server.MapPath(WtmImage), CoordX, CoordY
		  End If
		End If
		'calcolo le dimensioni: max Risposta permessa da IIS: 4MB 
		FileSize = objCSImage.FileSize
		If FileSize>4000000 Then	
		  %>
<img src="<%= FotoNome %>" />
<% 
		  Else
			  If Instr(FotoNomeFull, "png")>0 Then
				 Response.ContentType = "image/png"	
				 Response.BinaryWrite objCSImage2.PNGData
			  ElseIf Instr(FotoNomeFull, "gif")>0 Then
				 Response.ContentType = "image/gif"	
				 Response.BinaryWrite objCSImage2.GIFData
			  Else
				 Response.ContentType = "image/jpeg"	
				 Response.BinaryWrite objCSImage2.JPGData
			  End If
			  'Response.AddHeader "content-disposition","attachment; filename=imc-quorum."& FileTipo &""
		End If
		Set objCSImage2 = Nothing  
		Set objCSImage = Nothing
	End If
End If
%>
