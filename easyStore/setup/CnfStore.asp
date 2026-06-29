<%
'*** Layout pubblico
'**** percorso icone (compatibilità vecchi 
SELECT CASE cnfIcoStore
	CASE "Ico"
	BoxIcoPerc = eSIcoPerc					'icona standard
	CASE "IcoSquare"
	BoxIcoPerc = eSImgPerc & "square/"		'icona quadrata/rotonda
	CASE "IcoRect"
	BoxIcoPerc = eSImgPerc & "rect/"		'icona rettangolare
	CASE "IcoVert"
	BoxIcoPerc = eSImgPerc & "vert/"		'icona verticale
END SELECT

Dim bolCompraDaAnteprima			
Dim MostraPuntoMappa

bolCompraDaAnteprima = False	'consente l'acquisto da box anteprima
MostraPuntoMappa = "iframe"		'link, iframe, popup

'*** Campi opzionali Scheda
Const SchCodVedi = True   		'mostra il campo codice per le Schede
Const SchAnteprimaVedi = True
Const SchDescrVedi = True

Const SchNoteVedi = True
Const SchPrezzoVedi = False		'solo con SchMultiProd=False 
Const SchScontoVedi = False		'solo con SchMultiProd=False
Const SchNewsIDVedi = False 	'mostra il campo PageID per scheda catalogo
Const opzSchedeViste = True 

'*** Campi opzionali Mappa
Const OpzMappaStoreIndirizzo = True
Const OpzMappaStoreCap = False
Const OpzMappaStoreProv = False
Const OpzMappaStoreNazione = True

'*** Campi opzionali Prodotti
Const ProdCodVedi = True   			'mostra il campo codice per i prodotti
Const ProdPrezzoVedi = True
Const ProdScontoVedi = True			
Const ProdPrezzoAPartireDa = False
Const opzChiediInfoxProdDisponibilita = True

Dim arrProDisp(1,4), arrProDispStile(4)
Dim arrPeso(1,3), arrSpeseTrasp(1,2)
Dim arrCollection(2,3), arrStagione(1,2)

If opzProdSpecificaPeso = 2 Then 
	EtiPeso = "Dimensioni"
End If
''*** peso piccolo/medio / grande - impostare opzProdSpecificaPeso = 2
'*** impostare per fascia il peso minimo (a partire da)
arrPeso(0,0) = "1"		
arrPeso(1,0) = "pacco piccolo"
arrPeso(0,1) = "10000"
arrPeso(1,1) = "pacco medio"
arrPeso(0,2) = "50000"
arrPeso(1,2) = "pacco grande"
arrPeso(0,3) = "9000000"
arrPeso(1,3) = "ingombrante"

'*** arrSpeseTrasp
arrSpeseTrasp(0,0) = "0"
arrSpeseTrasp(1,0) = "costo standard"
arrSpeseTrasp(0,1) = "1"
arrSpeseTrasp(1,1) = "trasporto gratuito"
arrSpeseTrasp(0,2) = "2"
arrSpeseTrasp(1,2) = "ingombranti/da definire"

'** arrCollection - impostare cnfStoreCollezioni = True
arrCollection(0,0) = "1"
arrCollection(1,0) = "Unisex"
arrCollection(0,1) = "2"
arrCollection(1,1) = "Uomo"
'arrCollection(2,1) = "/easyUp/image/square/4_havaiana2_640x600447s_m.jpg"
arrCollection(0,2) = "3"
arrCollection(1,2) = "Donna"
'arrCollection(2,1) = "/easyUp/image/square/5_h3gy01bip8_0084_12508_m.jpg"
arrCollection(0,3) = "4"
arrCollection(1,3) = "Bambino"
'arrCollection(2,1) = "/easyUp/image/square/6_fredmellokids_1q346_m.jpg"


'** arrStagione - impostare cnfStoreStagioni = True
arrStagione(0,0) = "1"
arrStagione(1,0) = "Primavera/Estate"
arrStagione(0,1) = "2"
arrStagione(1,1) = "Autunno/Inverno"
arrStagione(0,2) = "3"
arrStagione(1,2) = "Tutte l'anno"

'''Disponibilità prodotti - impostare ProdDisponibilita = True
arrProDisp(0,0) = "0"
arrProDisp(1,0) = "Pronta Consegna"
arrProDisp(0,1) = "1"
arrProDisp(1,1) = "Disponibile in 15 gg."
arrProDisp(0,2) = "2"
arrProDisp(1,2) = "Disponibile su ordinazione"
arrProDisp(0,3) = "3"
arrProDisp(1,3) = "Temporaneamente non disponibile"
arrProDisp(0,4) = "4"
arrProDisp(1,4) = "Esaurito/Fuori produzione"
If lang=2 Then
	arrProDisp(1,0) = "Available"
	arrProDisp(1,1) = "Available in 15 gg."
	arrProDisp(1,2) = "Available order"
	arrProDisp(1,3) = "Temporarily not available"
	arrProDisp(1,4) = "Out of Stock "
End If

Const GiacenzaMaxStatusAcquistabile = 2		'Massima giacenza acquistabile (oltre: modulo ordine)

arrProDispStile(0) = "text-success"
arrProDispStile(1) = "text-warning"
arrProDispStile(2) = "text-info"
arrProDispStile(3) = "text-danger"
arrProDispStile(4) = "text-danger"
'*** LIMITAZIONE ACCESSO/VISIBILITA'/ACQUISTI
'*** Gallery / FotoExtra
Const FotoExtraIcoAuto = True		' Default = True: icona Scheda è la prima della serie; False: l'icona viene inserita a parte (compare box nella pagina inserimento foto)
Const StoreFotoExtraT = True		' titolo/testo breve foto aggiuntiva
Const StoreFotoExtraD = True		' didascalia/testo lungo foto aggiuntiva
Const ProdFototExtra = True 		'collega CatProdotti a FotoExtra / apre foto extra in shadowbox
Const AdvUploadIco = False		''per inviare separatamente l'icona (non ridimensionata automaticamente)

'***Moduli facoltativi
Const opzAdvEditor = True				' attiva editor avanzato
Const ListinoMostra = True				' mostra il Listino nella Gestione Store
Const opzModelliCategoriaCOD = "0"		' CategoriaID dei Ricambi/Accessori da associare
Const opzModelloxVarianti = True		' mette in relazione Modelli e Marche
Const opzModelloxTipo = False			' mette in relazione Modelli e una lista manuale
Const opzDuplicazioni = False
'*******---------------------------
'*** ATTENZIONE: opzRaggruppaSchede e opzUnisciSchede NON sono attivabili contemporaneamente
Const opzRaggruppaSchede = False		'default False: raggruppa gerarchicamente più schede sotto una "parent" lasciandole separate(es. Belocations, Cuervo)
Const opzUnisciSchede = False 	'default False : usnisci più schede in una sola multivarianti, cancella le originali
'*******---------------------------
''Lista Desideri
Const opzInviaMailxAggDesideri=False	 ''True = invio una mail per avvisare l'amministratore che qualcuno ha espresso un desiderio / ha richiesto disponibilità

'****OPZIONI DUPLICAZIONE: Attivare Const opzDuplicazioni = True (riga 126)
'' -----------------------------------------------------------------
Dim opzDuplicaProdotti, opzDuplicaImg, opzDuplicaAllegati
Dim opzDuplicaModelli, opzDuplicaInfoAggiuntive

opzDuplicaProdotti = True
opzDuplicaImg = True
opzDuplicaAllegati = True				'''tbl: tbldocumentiRelaz
opzDuplicaModelli = False				'''tbl: catschedexmodelli       
opzDuplicaInfoAggiuntive = True		'''tbl: catcustom    ATTEZIONE!! occorre configurare campi!!!

'**Composizione
Dim arrComposizGruppo(1)

arrComposizGruppo(0) = etiComposiz
arrComposizGruppo(1) = "Pietre"

'*** CARTELLA CAOLORI
Const ColoreIcoW = 100					
Const ColoreIcoH = 100
Const ColoreIcoImg = "spacer.gif"	'"secchio.png"

Const MostraColoreAttach = False
Const MostraColoreCod = False

Const ColoreImgPerc = "/easyUp/colori/"					' percorso del colore
Const ColoreLargePerc = "/easyUp/colori/zoom/"		    ' percorso del ingrandimento del colore

'*** campi personalizzati
Dim LSchTxtML(3,6)				'*** Scheda - campi facoltativi MultiLingua(numcampo,numlingua) - da terminare!!!
Dim LSchTxt(3), LSchNum(3), LSchBool(3), LSchUrl(3)		'*** Scheda - campi facoltativi
'Dim arrSchTxt1(1,2), i_txt
Dim LProdTxt(3), LProdNum(3), LProdBool(3) 				'*** Prodotti - campi facoltativi
Dim SchNumType(3), SchBolCampi(2,3), SchTxtType(3), SchUrlType(3)

'''****ESEMPIO: non cancellare
''LSchTxt(1) = "Perfume code"
''SchTxtType(1) = "checkbox"   
''arrSchTxt1(0,0) = "1"
''arrSchTxt1(1,0) = "mattino"
''arrSchTxt1(0,1) = "2"
''arrSchTxt1(1,1) = "pomeriggio"
''arrSchTxt1(0,2) = "3"
''arrSchTxt1(1,2) = "sera"
'arrSchTxt1 = CreaArrVarianti(2, 1)		'per modificare tramite Varianti. ATTENZIONE! serve ConnApri

LSchNum(1) = ""
LSchBool(1) = ""
LSchUrl(1) = ""
LProdTxt(1) = "" 
LProdNum(1) = ""
LProdBool(1) = ""
'LSchNum(1) = "Tipo Inserzione"
'SchNumType(1) = "select"
''SchBolCampi(0,1) = "Nuovo"
'SchBolCampi(1,1) = "Si" '(valore, NumeroCampo)

''Array campi facoltativi
'Dim arrSchNum1(1,2)
'arrSchNum1(0,1) = "1"
'arrSchNum1(1,1) = "Testo + Foto"
'arrSchNum1(0,1) = "2"
'arrSchNum1(1,1) = "Solo Testo"
'arrSchNum1(0,2) = "3"
'arrSchNum1(1,2) = "Solo Web"

FUNCTION DefinisciCoordTipo
	SELECT CASE Left(CategoriaCOD,3) 'DA SISTEMARE DEFINITIVAMENTE!!!!
		CASE "002" 'Vendite
		DefinisciCoordTipo = 1
		CASE "003" 'Locazioni
		DefinisciCoordTipo = 2
		'CASE "004" 'Cessione attività
		'DefinisciCoordTipo = 3
	END SELECT
	If DefinisciCoordTipo="" OR IsNull(DefinisciCoordTipo) Then DefinisciCoordTipo = 1
END FUNCTION

%>
