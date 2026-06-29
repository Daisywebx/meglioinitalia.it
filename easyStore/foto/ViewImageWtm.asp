<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
On error resume next
Response.Expires = 0
Response.Buffer = true
Response.Clear

Dim FotoNome, FotoNomeFull
Dim objCSImage, objFS
Dim objCSImage2
Dim BGColor
Dim FotoDestW, FotoDestH
Dim FileTipo
Dim CoordX, CoordY
Dim arrTmp, totTmp

BGColor = bgico

FotoNome = Fixtesto(Request("f"))
FotoDestW = FixNumInt(Request("w"),0)
FotoDestH = FixNumInt(Request("h"),0)

If instr(FotoNome,"/easyUp/")=0 Then
	FotoNome = "/easyUp/store/" & FotoNome
End If

'verifica dimensioni minime
If FotoDestW=0 OR FotoDestH=0 Then
	If instr(FotoNome,"zoom")>0 OR instr(FotoNome,"_z.")>0 Then
	  FotoDestW = MaxZoomW
	  FotoDestH = MaxZoomH
	Else
	  FotoDestW = SliderCst1W
	  FotoDestH = SliderCst1H
	End If
End If
FotoDestW = cdbl(FotoDestW)
FotoDestH = cdbl(FotoDestH)

If cnfStoreAttivaWatermark = True Then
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
	'aggiungo carta se foto troppo piccola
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
		Response.write "<p class=""evidenza"">Formato non supportato</p>"
		errore = errore + 1
	END SELECT
	
	'*** Verifica se esiste l'immagine, se no nofoto
	If INSTR(lcase(FotoNome),"easyup")=0 Then FotoNome = eSImgPerc & FotoNome
	If bolEsisteImg(FotoNome)=False Then 
		FotoNome = NoFoto		
	End If

	If errore=0 Then
		FotoNomeFull = Server.MapPath(FotoNome)
		Set objCSImage = Server.CreateObject("csImageFile.Manage")
		objCSImage.ReadFile FotoNomeFull
		'*** verifica dimensioni
		If objCSImage.Width>FotoDestW OR objCSImage.Height>FotoDestH Then 
			objCSImage.ResizeFit FotoDestW, FotoDestH
		End If
		FotoW = objCSImage.Width
		FotoH = objCSImage.Height
		'*** Per portare l'immagine alle dimensioni prefissate
		Set objCSImage2 = Server.CreateObject("csImageFile.Manage")
		objCSImage2.NewImage FotoDestW, FotoDestH, BGColor
		If FileTipo="png" OR FileTipo="gif" Then
			objCSImage2.Transparent = True 
			objCSImage2.TransparentColor = cnfTransparentColor
		  End If
		CoordX = cint((FotoDestW-FotoW)\2)
		CoordY = cint((FotoDestH-FotoH)\2)
		objCSImage2.MergeBackHDC objCSImage.BMPHandle, CoordX, CoordY
		'applico il watermark
		CoordX = cint((FotoDestW-Wtm_width)\2)
		CoordY = cint((FotoDestH-Wtm_height)\2)
		If bolEsisteImg(WtmImage)=True Then
			objCSImage2.MergeBack Server.MapPath(WtmImage), CoordX, CoordY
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
		End If
		Set objCSImage2 = Nothing  
		Set objCSImage = Nothing
	End If
End If
%>
