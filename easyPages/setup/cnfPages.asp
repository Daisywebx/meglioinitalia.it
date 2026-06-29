<% 
Dim ModSurvey
'*** CategoriaCOD riservata alla navigazione; modificare solo se indispensabile
Const CategoriaCODNavPred = "001"	
Const CategoriaIDNavPred = 1	
Const opzLeggiFileNews = False 		'mettere a True in caso di importazione sistemi vecchi

'*** opzTestoScorrevole
Const opzTestoScorrevole = True				' testo scorrevole
Const opzTestoScorrevoleTotCampi = 1		' ATTENZIONE: se >1 perdo multilingua
Const opzTestoScorrevoleMultilingua = False	' ATTENZIONE: opzTestoScorrevoleTotCampi deve essere 1

'*** Campi opzionali
Dim opzPageTestoLat, opzPageBgcolor
Dim opzPageSottotitolo, opzPageOcchiello, opzNewsAccordion
Dim NewsTxt(3),NewsBool(3), NewsUrl(3), NewsUrlType(3) 
Dim NewsNum(3), NewsNumType(3)', arrNewsNum2(1,2)

If CDSN = "aldersoft.com" Then
	opzPageTestoLat = False
	opzPageBgcolor = True
	opzNewsAccordion = True
	ModSurvey = True
Else
	opzPageTestoLat = True
	opzPageBgcolor = False
	opzNewsAccordion = False
	ModSurvey = False
End If
opzPageSottotitolo = True		
opzPageOcchiello = True
opzPageSottotitolo = True		
opzPageOcchiello = True

NewsTxt(1) = "Fonte"
'NewsTxt(2) = "Testo 2"
'NewsTxt(3) = "Testo 3"
NewsUrl(1) = "URL autore"
NewsUrlType(1) = "url"
'NewsUrl(2) = "Video 2"
'NewsUrlType(2) = "video"
'NewsUrl(3) = "Video 3"
'NewsUrlType(3) = "video"
NewsNum(1) = "Regione"
NewsNumType(1) = "select"


'*** Gallery / FotoExtra
Const AdvUploadFoto = False				' funzioni avanzate invio Immagini (solo webmaster)
Const CnfFotoExtraT = True				' titolo/testo breve foto aggiuntiva
Const CnfFotoExtraD = True				' didascalia/testo lungo foto aggiuntiva
Const CnfMostraDataPub = True

Dim CnfMostraDataDurata

SUB PagesImpostaCampiOpz(CategoriaCOD)
	NewsTxt(1) = "Fonte"
	NewsUrl(1) = "URL autore"
	NewsUrlType(1) = "url"
	NewsNum(1) = "Regione"
	NewsNumType(1) = "select"

	SELECT CASE left(CategoriaCOD,3)
	CASE "03C"	
		CnfMostraDataDurata = True
	CASE Else
		CnfMostraDataDurata = False
  	END SELECT
End Sub
%>
