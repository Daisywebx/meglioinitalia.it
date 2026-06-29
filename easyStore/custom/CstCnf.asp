<% 
SUB TipoInput
	SELECT CASE NomeCampo
	Case "Txt1" & LangArea, "Txt2"& LangArea, "Txt3"& LangArea, "Txt4"& LangArea, "Txt5"& LangArea
		TipoCampo = "Textarea"
		
	CASE "Txt99"& LangArea
		TipoCampo = "Select"
		Redim arrValori(1,3)
		arrValori(0,0) = "0"
		arrValori(0,1) = "1"
		arrValori(0,2) = "2"
		arrValori(0,3) = "3"
		arrValori(1,0) = ""
		arrValori(1,1) = "Abitabile"
		arrValori(1,2) = "Cucinotto"
		arrValori(1,3) = "Angolo cottura"

  CASE "Txt8"& LangArea
		TipoCampo = "hidden"
    ' non visibile al pubblico

  'CASE "Txt8"& LangArea
	'	TipoCampo = "valuta"  
	
  CASE "Num98"
		TipoCampo = "Select"
		Redim arrValori(1,3)
		arrValori(0,0) = "0"
		arrValori(0,1) = "1"
		arrValori(0,2) = "2"
		arrValori(0,3) = "3"	
		arrValori(1,0) = ""
		arrValori(1,1) = "Autonomo"
		arrValori(1,2) = "Centralizzato"
		arrValori(1,3) = "Gasolio"		
			

	CASE "Num99"
		TipoCampo = "Select"
		Redim arrValori(1,7)
		arrValori(0,0) = "0"
		arrValori(0,1) = "1"
		arrValori(0,2) = "2"
		arrValori(0,3) = "3"
		arrValori(0,4) = "4"
		arrValori(0,5) = "5"
		arrValori(0,6) = "6"
		arrValori(0,7) = "7"	
		arrValori(1,0) = ""
		arrValori(1,1) = "Ordinato"
		arrValori(1,2) = "Ristrutturato"
		arrValori(1,3) = "Da ristrutturare"
		arrValori(1,4) = "Parzialmente riordinato"
		arrValori(1,5) = "In costruzione"
		arrValori(1,6) = "Abitabile"
		arrValori(1,7) = "Finemente ristrutturato"		
	
	
	CASE Else
		TipoCampo = left(NomeCampo,3)
	END SELECT
End SUB

Dim arrEti(40), arrCampi	''arrCampi(16,3)
Dim LCustomTitoli(5,1)    ' (etichetta, riga in cui comparire)
Dim yTitolo, yCampi
Dim contaTxt, contaNum, contaBol 
Dim strCstCampi, strCstCampiPred
Dim arrValori, i_valore
Dim CampoIPE

CampoIPE = "Txt4"& LangArea		'ATTENZIONE!!! Campo IPE *deve* essere testo
strCstCampi = " Num1, Num2, Num3, Num4, Num5, Txt1"& LangArea&", Num6, Bol1, Bol2, Num7, Num8,Num9, Bol3, Bol4, Num10,Bol5,Num11,Bol6,Num12, Bol7,Num13,Num14,Bol8,Num15,Num16, Bol9, Num17, Txt2"& LangArea&", Txt3"& LangArea&", Txt4"& LangArea&", Num18, Bol10, Bol11,Txt5"& LangArea&", Num19, Txt6"& LangArea&",Txt7"& LangArea&", Txt8"& LangArea&", Txt9"& LangArea&", Txt10"& LangArea&", Txt11"& LangArea
arrCampi = split(strCstCampi,",")

'**** 1 - Definizione etichette da importare/mostrare
If lang=1 Then
  arrEti(0) = "Numero vani"                     'Num1
  arrEti(1) = "Numero stanze doppie"            'Num2
  arrEti(2) = "Numero stanze singole"           'Num3
  arrEti(3) = "Numero bagni con finestra"       'Num4
  arrEti(4) = "Numero bagni senza finestra"     'Num5
  arrEti(5) = "Cucina"                          'Txt1
  arrEti(6) = "Piano"                           'Num6
  arrEti(7) = "Ascensore"                       'Bol1
  arrEti(8) = "Box"                             'Bol2
  arrEti(9) = "Box mq"                          'Num7
  arrEti(10) = "Posto auto Privato"             'Num8
  arrEti(11) = "Posto auto Comune"              'Num9
  arrEti(12) = "Cantina"                        'Bol3
  arrEti(13) = "Magazzino"                      'Bol4
  arrEti(14) = "Magazzino mq"                   'Num10
  arrEti(15) = "Giardino"                       'Bol5
  arrEti(16) = "Giardino mq"                    'Num11
  arrEti(17) = "Terreno"                        'Bol6
  arrEti(18) = "Terreno mq"                     'Num12
  arrEti(19) = "Balcone"                        'Bol7
  arrEti(20) = "Balcone mq"                     'Num13
  arrEti(21) = "N. balconi"                     'Num14
  arrEti(22) = "Terrazzo"                       'Bol8
  arrEti(23) = "Terrazzo mq"                    'Num15
  arrEti(24) = "N. terrazzi"                    'Num16
  arrEti(25) = "Vista mare"                     'Bol9
  arrEti(26) = "Vista mare lati"                'Num17
  arrEti(27) = "Vista"                          'Txt2
  arrEti(28) = "Classe Energetica (ACE)"        'Txt3
  arrEti(29) = "IPE"                            'Txt4
  arrEti(30) = "Tipo Riscaldamento"             'Num18
  arrEti(31) = "Arredato"                       'Bol10
  arrEti(32) = "Parz. arredato"                 'Bol11
  arrEti(33) = "Anno Costruzione"               'Txt5
  arrEti(34) = "Stato attuale"                  'Num19
  arrEti(35) = "Spese condominio"               'Txt6
  arrEti(36) = "Rendita catasto"                'Txt7
  arrEti(37) = "Agenzia/Collaboratore"          'Txt8
  arrEti(38) = "Distanza dalla Stazione"        'Txt9
  arrEti(39) = "Distanza dall'Autostrada"       'Txt10
  arrEti(40) = "Distanza dal Mare"              'Txt11
Else
   arrEti(0) = "Numero vani"                     'Num1
  arrEti(1) = "Numero stanze doppie"            'Num2
  arrEti(2) = "Numero stanze singole"           'Num3
  arrEti(3) = "Numero bagni con finestra"       'Num4
  arrEti(4) = "Numero bagni senza finestra"     'Num5
  arrEti(5) = "Cucina"                          'Txt1
  arrEti(6) = "Piano"                           'Num6
  arrEti(7) = "Ascensore"                       'Bol1
  arrEti(8) = "Box"                             'Bol2
  arrEti(9) = "Box mq"                          'Num7
  arrEti(10) = "Posto auto Privato"             'Num8
  arrEti(11) = "Posto auto Comune"              'Num9
  arrEti(12) = "Cantina"                        'Bol3
  arrEti(13) = "Magazzino"                      'Bol4
  arrEti(14) = "Magazzino mq"                   'Num10
  arrEti(15) = "Giardino"                       'Bol5
  arrEti(16) = "Giardino mq"                    'Num11
  arrEti(17) = "Terreno"                        'Bol6
  arrEti(18) = "Terreno mq"                     'Num12
  arrEti(19) = "Balcone"                        'Bol7
  arrEti(20) = "Balcone mq"                     'Num13
  arrEti(21) = "N. balconi"                     'Num14
  arrEti(22) = "Terrazzo"                       'Bol8
  arrEti(23) = "Terrazzo mq"                    'Num15
  arrEti(24) = "N. terrazzi"                    'Num16
  arrEti(25) = "Vista mare"                     'Bol9
  arrEti(26) = "Vista mare lati"                'Num17
  arrEti(27) = "Vista"                          'Txt2
  arrEti(28) = "Classe Energetica (ACE)"        'Txt3
  arrEti(29) = "IPE"                            'Txt4
  arrEti(30) = "Tipo Riscaldamento"             'Num18
  arrEti(31) = "Arredato"                       'Bol10
  arrEti(32) = "Parz. arredato"                 'Bol11
  arrEti(33) = "Anno Costruzione"               'Txt5
  arrEti(34) = "Stato attuale"                  'Num19
  arrEti(35) = "Spese condominio"               'Txt6
  arrEti(36) = "Rendita catasto"                'Txt7
  arrEti(37) = "Agenzia/Collaboratore"          'Txt8
  arrEti(38) = "Distanza dalla Stazione"        'Txt9
  arrEti(39) = "Distanza dall'Autostrada"       'Txt10
  arrEti(40) = "Distanza dal Mare"              'Txt11
End If

strCstCampiPred = replace(strCstCampi,suffix(lang), suffix(LangPred))
'*** Campi di destinazione del DB
'contaTxt = 0
'contaNum = 0
'contaBol = 0
'For yCampi=0 to UBound(arrEti)
'	If yCampi=5 Then
'		ContaNum = ContaNum + 1
'		arrCampi(yCampi) = "Num" & contaNum
'		'arrCampi(yCampi) = "Bol" & yCampi+1
'	Else
'		contaTxt = contaTxt + 1
'		arrCampi(yCampi) = "Txt"& contaTxt & LangArea&"
'	End If
'Next
'
'LCustomTitoli(0,0) = ""
'LCustomTitoli(1,0) = ""
'LCustomTitoli(2,0) = ""
'LCustomTitoli(0,1) = 999
'LCustomTitoli(1,1) = 999
'LCustomTitoli(2,1) = 999


%>