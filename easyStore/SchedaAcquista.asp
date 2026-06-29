<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncForm.asp"-->
<!--#include virtual="/easyAdmin/function/fncMail.asp"-->
<!--#include virtual="/easyAdmin/function/fncLocalita.asp"-->
<!--include virtual="/easyAdmin/function/fncGallery.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
ModuloID = 2
MostraTopSlider = False
MostraTitoloPagina = False
MostraBreadcrumbs = False
'*** Menu laterali
'If StoreSchedaMenuSx = False Then MenuSxSize = 0
'If StoreSchedaMenuDx = False Then MenuDxSize = 0
'ContSize = ContSize + MenuSxSize + MenuDxSize
Const SizeColImages = "col-lg-6 col-md-6"
Const SizeColDescr = "col-lg-6 col-md-6"
FrmColLabel = "col-lg-12"
FrmColInput = "col-lg-12"

Dim SchedaID, ProdottoID
Dim SchedaTitolo, SchedaDescr, SchedaIco, ProdottoNome, SchVisibile
DIm ProdPrezzo, ProdSconto, ProdMinord, ProdMaxord, ProdDisponibilita
Dim pagamento, copie, ImportoTot
Dim PagCoordinate, PagCosto, PagFormula, SpedCosto, PagIBAN
Dim nome, cognome, indirizzo, cap, citta, prov
Dim codfisc
Dim tel1, tel2
Dim messaggio, testo, conferma
Dim email, blnMail
Dim fromWho, toWho, toBcc, Subject, Body 
Dim SQL, rs, SqlElencoCampi
Dim i
Dim arrProv, ArrNazione
Dim nazione

pagamento = "Paypal"
SpedCosto = 0
PagCosto = 0

Redim arrCampiObbligatori(1,9)
arrCampiObbligatori(0,0) = "cognome"
arrCampiObbligatori(1,0) = LCognome
arrCampiObbligatori(0,1) = "nome"
arrCampiObbligatori(1,1) = LNome
arrCampiObbligatori(0,2) = "indirizzo"
arrCampiObbligatori(1,2) = Lindirizzo
arrCampiObbligatori(0,3) = "cap"
arrCampiObbligatori(1,3) = Lcap
arrCampiObbligatori(0,4) = "citta"
arrCampiObbligatori(1,4) = LCitta
arrCampiObbligatori(0,5) = "prov"
arrCampiObbligatori(1,5) = Lprov
arrCampiObbligatori(0,6) = "nazione"
arrCampiObbligatori(1,6) = LNazione
arrCampiObbligatori(0,7) = "tel1"
arrCampiObbligatori(1,7) = LTel1
arrCampiObbligatori(0,8) = "email"
arrCampiObbligatori(1,8) = LEmail
arrCampiObbligatori(0,9) = "codfisc"
arrCampiObbligatori(1,9) = LCodFisc
		  
		  
SchedaID = FixNumInt(Request("SchedaID"),0)
If SchedaID=0 Then SchedaID = FixNumInt(Request("ID"),0)
ProdottoID = FixNumInt(Request("ProdottoID"),0)
ProdPrezzo = Fixtesto(Request("ProdPrezzo"))
copie = FixNumInt(Request("copie"),1)
messaggio = FixTestoEditor(Request("messaggio"))
email = Fixtesto(Request("email"))
nome = FixDatiInput(Request("nome"))
cognome = FixDatiInput(Request("cognome"))
codfisc = FixDatiInput(Request("codfisc"))
indirizzo = FixDatiInput(Request("indirizzo"))
cap = FixDatiInput(Request("cap"))
citta = FixDatiInput(Request("citta"))
prov = FixDatiInput(Request("prov"))
nazione = "IT"	'FixDatiInput(Request("nazione"))
tel1 = FixDatiInput(Request("tel1"))
tel2 = FixDatiInput(Request("tel2 "))
If nazione = "" OR nazione="0" Then nazione = "IT"
'AZIONI PREVISTE
'1 - Errore
'2 - Form
'3 - Invio form (co conferma = True)

If Request("conferma")="" OR request("error")<>"" Then
	conferma = False
Else
	conferma = FixBoolean(Request("conferma"))
End If

ConnectionApri()
arrProv = CreaArrayProv("")
arrNazione = CreaArrayNazioni("")
Set rs = Server.CreateObject("ADODB.Recordset")

If TipoUtente>999 Then
	SQL = "SELECT nome, cognome, codfisc, email, nick, indirizzo, cap, citta, provincia, tel1, tel2"
	SQL = SQL & " FROM anagrafica"
	SQL = SQL & " WHERE AnagraficaID=" & IDUtente
	rs.Open SQL, connection
	If Not rs.EOF Then
		email = rs("email")
		nome = rs("nome")
		cognome = rs("cognome") & " [ " & rs("nick") & " ]"
		codfisc = rs("codfisc")
		indirizzo = rs("indirizzo")
		cap = rs("cap")
		citta = rs("citta") & " " & rs("provincia")
		tel1 = rs("tel1")
		tel2 = rs("tel2")
	End If
	rs.close
End If


If SchedaID = 0 Then
	errore = errore + 1
	msgerrore = "Siamo spiacenti: opera indicata non valida"
Else
	SqlElencoCampi = " CatSchede.SchNome"& LangArea & ", SchAnteprima"& LangArea & ", SchFotom, ProdNome"& LangArea & ", ProdDisponibilita, ProdPrezzo, ProdSconto, ProdListino1, ProdListino2, ProdListino3, ProdSconto1, ProdSconto2, ProdSconto3, ProdMinord, ProdMaxOrd"
  If opzVarianti=True Then
	  SqlElencoCampi = SqlElencoCampi & ", Varianti.VarNome"& LangArea 
  End If
  SqlElencoCampi = SqlElencoCampi &", Categoria.CategoriaCOD, Categoria.CatNome"&LangArea &", Settore.SettoreNome"& LangArea
  If CnfStoreCategorieLivMax=3 Then 
	  SqlElencoCampi = SqlElencoCampi &", SottoCategoria.SubCatNome" & LangArea 
  End If
  SQL = "SELECT "& SqlElencoCampi & eSJoinSQL
  SQL = SQL & eSSelectSQL & " AND CatSchede.SchedaID="& SchedaID
  If ProdottoID>0 Then 
  	SQL = SQL & " AND CatProdotti.ProdottoID=" & ProdottoID
  End If
'  Response.Write(SQL)
'  Response.End
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If Not rs.EOF Then
  	CategoriaCOD = rs("CategoriaCOD")
	CategoriaNome = rs("CatNome"& LangArea)
	SettoreNome = rs("SettoreNome"& LangArea)
	If opzVarianti=True Then VarNome = rs("VarNome"&LangArea)
	SchedaTitolo = rs("SchNome"& LangArea)
	SchedaDescr= rs("SchAnteprima"& LangArea)
	SchedaIco = rs("SchFotom")
	ProdottoNome = rs("ProdNome"& LangArea)
	ProdSconto = rs("ProdSconto")
	ProdPrezzo = rs("ProdPrezzo")
	ProdMinord = rs("ProdMinord")
	ProdMaxOrd = rs("ProdMaxOrd")
	ProdDisponibilita = rs("ProdDisponibilita")
  End If
  rs.close
End If

If errore =0 AND conferma = True Then 
	SQL = "SELECT PagCosto, PagFormula, PagCoordinate FROM ComPagamenti WHERE PagamentiID=7"
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	PagCoordinate = rs("PagCoordinate")	
	PagCosto = rs("PagCosto")	
	PagFormula = rs("PagFormula")	'da completare!!!!
	rs.close

	'Costo spedizione!!!!!!!!!

	If lang>1 Then
		TitoloPagina = "Thank you!"
	Else
		TitoloPagina = "Grazie!"
	End If
	MostraTitoloPagina = True
End If
Set rs = Nothing

'*** ELENCO DATI E CAMPI CUSTOM
'**** dimensione etichette e campi
pgRowLabelClass = "col-xl-3 col-lg-4 col-md-6 col-12"	'se vuota non viene mostrata l'etichetta
pgRowCampoClass = "col-xl-9 col-lg-8 col-md-6 col-12"

ProdPrezzo = FixDecimal4Calc(ProdPrezzo,-1)
PagCosto = FixDecimal4Calc(PagCosto,-1) 
SpedCosto = FixDecimal4Calc(SpedCosto,-1) 
ImportoTot = (ProdPrezzo*copie) + PagCosto + SpedCosto
If ImportoTot = 0 Then 
	errore = errore + 1
	msgerrore = "Siamo spiacenti: operazione non valida"
End If

PagCoordinate = "info@emanuelaspera.it"
PagIBAN = "IT62B0306901404100000016353"
PaginaCanonical = "/easyStore/SchedaAcquista.asp"
%>
<!doctype html>
<html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#">
<!-- InstanceBegin template="/Templates/base.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= SnippetTitolo %></title>
<!-- InstanceEndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head>
<!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= cssBodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- InstanceBeginEditable name="fullwidth-top" --><!-- InstanceEndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- InstanceBeginEditable name="contenuto" -->
        <div class="pagecont">
			<%
			If Err OR errore>0 Then
				RiepilogoErrori()
			Else		' errore = 0
				'*** INVIO FORM 
				If conferma = True  Then
					If nome = "" OR cognome="" Then
						errorform "Occorre indicare il nome completo", backpage
					End If
					If indirizzo = "" OR cap="" OR citta="" OR prov="" OR prov="0" Then
						errorform "Occorre indicare l'indirizzo completo", backpage
					End If
					If codfisc = "" Then
						errorform "Occorre indicare il Codice Fiscale", backpage
					End If
					If tel1 = "" AND tel2="" Then
						errorform "Occorre indicare un recapito telefonico", backpage
					End If
					If email = "" Then
						errorform "Occorre indicare l'indirizzo Email", backpage
					Else
						blnMail = CheckMail(email)
						'Response.write email & "//" & CheckMail(email)				
						'If blnMail=False Then
						'	errorform "Indirizzo <b>Email</b> non valido - <b>Email</b> address is not valid", backpage
						'End If
					End If
					' If pagamento="0" Then
					' 	errorform "Occorre indicare le modalità di pagamento", backpage
					' End If
					%>		
					<!--#include virtual="/easyStore/partials/payMail_inc.asp"-->	
					<%
				Else	'conferma false
					'**** FORM VENDITA
					%>
					<!--#include virtual="/easyStore/partials/payForm_inc.asp"-->	
					<%
				End If 'conferma
			End If	'Errore
			%>
        </div>
        <!-- InstanceEndEditable --> 
		</main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menuDx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- InstanceBeginEditable name="fullwidth-bottom" --><!-- InstanceEndEditable -->
  <div id="page-note"><!-- InstanceBeginEditable name="note" --><!-- InstanceEndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd -->
</html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->