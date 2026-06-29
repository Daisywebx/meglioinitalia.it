<%
LangArea = "_" & l(lang) 

'*** Generale
Const ePIco = True
Const Portalemappa = True
Const Portaleins = False
Const Portalenews = False
Const Portalegallery = False
Const Eventi = False
Const OpzInserisciUrlGoogle = False		'decido se inserire l'url del risultato di Google oppure No (Lo costruiamo noi)
Const OpzInserisciUrlLang = True
Const opzContaClick = False

'*** Layout
Const ePPromoMax = 0
Const ePNovitaMax = 0

'*** Campi opzionali
Const ePIndirizzo = True
Const ePTelefoni = True
Const ePMailAggiuntive = True
Const ePCitta = True

'**** Evidenza
Const epEvid1Max = 20											' max chiavi per l'evid1
Const epEvidIco1 = "/easyAdmin/images/store/New.png"			' Evid1
Const epEvidIco1_Off = "/easyAdmin/images/store/New_off.png"
'Const Evid1Full = False 		
Const epEvid2Max = 0										' max chiavi per l'evid2
'Const Evid2Full = False 								' se True viene mostrata descr breve/dati aggiuntivi
Const epEvidIco2 = "/easyAdmin/images/Evidenza2.png"		' Evid2
Const ePEvidIco2_Off = "/easyAdmin/images/Evidenza2_Off.png"
Const ePEvid3Max = 0										' max chiavi per l'evid3
'Const Evid3Full = False 								' se True viene mostrata descr breve/dati aggiuntivi
Const ePEvidIco3 = "/easyAdmin/images/Evidenza3.png"		' Evid3
Const ePEvidIco3_Off = "/easyAdmin/images/Evidenza3_Off.png"

Dim ePDoubleView

ePDoubleView = False
If RilevaMobile=True Then ePDoubleView = False
LEvid1 ="Evidenza"
LEvid2 = ""
LEvid3 = "" 						

Dim ePltxt(3), ePlnum(3), ePlbool(3)
Dim arrPOTipo(1,3)
Const POTipoIscrizione = 2
'arrPOTipo(0,0) = "1"
'arrPOTipo(1,0) = "Periodo di prova (gratuito)"
arrPOTipo(0,1) = "2"
arrPOTipo(1,1) = "Iscritto"
arrPOTipo(0,2) = "3"
arrPOTipo(1,2) = "Contatto Aldersoft"
arrPOTipo(0,3) = "4"
arrPOTipo(1,3) = "Cliente Aldersoft"

ePltxt(1) = ""
ePltxt(2) = ""
ePltxt(3) = ""
ePlnum(1) = ""
ePlnum(2) = ""
ePlnum(3) = ""
ePlbool(1) = ""
ePlbool(2) = ""
ePlbool(3) = ""


'*** easyMap - TEMP
FUNCTION DefinisciCoordTipo
	'SELECT CASE Left(CategoriaCOD,3) 'DA SISTEMARE DEFINITIVAMENTE!!!!
	' 	CASE "002" 'Vendite
	' 	DefinisciCoordTipo = 1
	' 	CASE "003" 'Locazioni
	' 	DefinisciCoordTipo = 2
	' 	'CASE "004" 'Cessione attività
	' 	'DefinisciCoordTipo = 3
	' END SELECT
	    If DefinisciCoordTipo="" OR IsNull(DefinisciCoordTipo) Then DefinisciCoordTipo = 1
END FUNCTION
%>