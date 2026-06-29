<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
If TipoUtente<PortaleInsUtenti Then
	Response.Redirect "/easyAdmin/index.asp"
End If 

TitoloPagina = "Inserisci / Modifica inserzioni"
%>
<!doctype html><html lang="<%= strLang %>" prefix="og: http://ogp.me/ns#"><!-- #BeginTemplate "/Templates/base.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" --> 
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<meta name="description" content="<%= defaultDescription %>">
<meta name="keywords" content="<%= defaultKeywords %>">
<meta name="robots" content="<%= IndicizzaMotori %>">
<meta name="web_author" content="Aldersoft / www.aldersoft.com">
<% If PaginaCanonical<>"" Then %>
<link rel="canonical" href="<%= PaginaCanonical %>">
<% End If %>
<!--#include virtual="/pagine/stile_inc.asp"-->
<!--#include virtual="/pagine/taghead_inc.asp" -->
<!-- #BeginEditable "head" --> 
<script type="text/javascript">
function CheckTesto(form) {
var sTesto=form.descr.value;
var sNum=form.contacaratteri;
if (sTesto.length<=<%= PortaleLendescr %>)
	sNum.value='<%= MsgAddDigit %> ' + (<%= PortaleLendescr %>-sTesto.length) + ' <%= EtiDigit %>';
else
	sNum.value='<%= MsgRemoveDigit %> ' + (sTesto.length-<%= PortaleLendescr %>) + ' <%= EtiDigit %>';
}
</script>
<!-- #EndEditable -->
</head><!--[if lt IE 7]> <body class="no-js ie6 oldie"> <![endif]-->
<!--[if IE 7]>    <body class="no-js ie7 oldie"> <![endif]-->
<!--[if IE 8]>    <body class="no-js ie8 oldie"> <![endif]-->
<!--[if gt IE 8 | !(IE)]><!-->
<body class="<%= BodyClass %>">
<!--#include virtual="/pagine/tagbody_inc.asp" --> 
<!--<![endif]--> 
<!--[if lt IE 7]><p class="browsehappy"><strong>Stai usando un browser troppo vecchio!</strong>. Per favore aggiorna il tuo browser per avere un'esperienza di navigazione migliore.</p><![endif]--> 

<!--#include virtual="/pagine/header_inc.asp" --><!-- #BeginEditable "fullwidth-top" --><!-- #EndEditable -->
<div id="pagewrap" class="flex-shrink-0">
  <div class="<%= cnfStileGriglia %> clearfix">
    <div class="row flex-xl-nowrap">
      <main id="page-cont" class="<%= ContColumns %> bd-content" role="main"> 
        <!--#include virtual="/pagine/titolo_inc.asp" --> <!-- #BeginEditable "contenuto" --> 
      <% 
Dim IDinserzioni
Dim txt(3), num(3)
Dim descr, foto, prezzo
Dim ModuloID
Dim SQL, rs
Dim totInserzioni
Dim i

IDinserzioni= Request("ID")
ModuloID = PortaleInserzioniCat
backpage = "javascript:history.go(-1);"
If request("error")="1" Then
	azione = "correggi"
Else
	If IDinserzioni="" Then
		azione = "inserisci"
	Else
		azione = "modifica"
	End If
End If

Set rs = Server.CreateObject("ADODB.Recordset")

'*** INIZIO verifica limite inserzioni
If azione="inserisci" AND TipoUtente=PortaleinsUtenti Then
	SQL="SELECT COUNT (InserzioniID) as totInserzioni FROM Portaleinserzioni WHERE AnagraficaID=" & IDutente
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	totInserzioni = rs("totInserzioni")
	If totInserzioni >= PortaleinsMax Then
		azione = "verificaDB"
		errorform "E' stato raggiunto il numero massimo di inserzioni che  possibile inserire", backpage
	End If
End If
'*** FINE verifica limite inserzioni

If azione="modifica" Then
	SQL = "SELECT Portaleinserzioni.CategoriaID, Portaleinserzioni.PIdescr, Portaleinserzioni.PIprezzo, Portaleinserzioni.PItxt1, Portaleinserzioni.PItxt2, Portaleinserzioni.PItxt3, Portaleinserzioni.PInum1, Portaleinserzioni.PInum2, Portaleinserzioni.PInum3, Portaleinserzioni.PIfoto FROM Portaleinserzioni"
	SQL = SQL & " WHERE InserzioniID=" & IDinserzioni
	If TipoUtente<Redazione Then
		SQL = SQL & " AND AnagraficaID="  & IDutente
	End If
	rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
	If not rs.EOF Then
		CategoriaID = rs("CategoriaID")
		SettoreID = left(CategoriaID,3) 
		descr = rs("PIdescr")
		prezzo = rs("PIprezzo")
		foto = rs("PIfoto")
		For i = 1 to 3
			txt(i) = rs("PItxt" & i)
			num(i) = rs("PInum" & i)
		Next
	End If 'rs.EOF
rs.close
Set rs = Nothing 
End If 'modifica
If azione="correggi" Then
	CategoriaID = request("CategoriaID")
	SettoreID = left(CategoriaID,3) 
	descr = request("descr")
	prezzo = request("prezzo")
	foto = request("foto")
	For i = 1 to 3
		txt(i) = request("txt" & i)
		num(i) = request("num" & i)
	Next
End If 'correggi
%>
      <p>I campi a fondo colorato sono <b>obbligatori</b></p>
      <table cellpadding="0" cellspacing="0" width="100%">
        <tr> 
          <td valign="top" class="bg1"><form action="/easyPortal/inserzioni/InsAggiorna.asp" method="post" name="inserzioni" id="inserzioni">
              <table width="100%" cellpadding="1" cellspacing="1" bgcolor="#FFFFFF">
                <tr> 
                  <td width="120"> <div class="label"><%= Portalelcat %></div></td>
                  <td class="bg1"> <!--#include virtual="/easyAdmin/categorie/List_sub.asp"--> </td>
                </tr>
                <tr> 
                  <td width="120" valign="top"> <div class="label"><%= Portaleldescr %></div>
                    max <%= PortaleLenDescr %> caratteri</td>
                  <td td="td" class="bg1"> <textarea name="descr" cols="45" rows="4"><%=descr%></textarea> 
                    <br /> 
                    <input type="text" name="contacaratteri" value="conta i caratteri inseriti" size="45" /> 
                    <input type="button" name="btnVerifica" value="conta" onClick="return CheckTesto(this.form)" />                  </td>
                </tr>
                <% For i=1 to 3 %>
                <% If ePltxt(i)<>"" Then %>
                <tr> 
                  <td width="120"> <div class="label"><%= ePltxt(i) %></div></td>
                  <td><input type="text" name="txt<%= i %>" value="<%= txt(i) %>" size="30" />                  </td>
                </tr>
                <% End If %>
                <% Next%>
                <% For i=1 to 3 %>
                <% If ePlnum(i)<>"" Then %>
                <tr> 
                  <td width="120"> <div class="label"><%= ePlnum(i) %></div></td>
                  <td><input type="text" name="num<%= i %>" value="<%= num(i) %>" size="10" />                  </td>
                </tr>
                <% End If %>
                <% Next %>
                <tr> 
                  <td width="120" valign="top"> <div class="label"><%= Portalelprezzo %></div></td>
                  <td><input name="prezzo" type="text" id="prezzo" value="<%=prezzo%>" size="10" /> 
                    &euro; </td>
                </tr>
                <tr> 
                  <td colspan="2" ><input type="hidden" name="IDinserzioni" value="<%= IDinserzioni %>" /> 
                    <input type="submit" value="Invia" /> </td>
                </tr>
              </table>
          </form></td>
        </tr>
      </table>
      <!-- #EndEditable --> </main>
      <% If MenuSxSize>0 Then %>
      <div id="menusx" class="<%= MenuSxColumns %> bd-sidebar"> 
        <!--#include virtual="/pagine/menusx_inc.asp" --> 
      </div>
      <% End If %>
      <% If MenuDxSize>0 Then %>
      <nav class="<%= MenuDxColumns %> bd-toc" aria-label="Secondary navigation"><!--#include virtual="/pagine/menudx_inc.asp" --></nav>
      <% End If %>
    </div>
  </div>
  <!--// rox + cnfStileGriglia --> 
  <!-- #BeginEditable "fullwidth-bottom" -->&nbsp;<!-- #EndEditable -->
  <div id="page-note"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
</div>
<!--/ pagewrap --> 
<!--#include virtual="/pagine/footer_inc.asp" --> 
<!--#include virtual="/pagine/javascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
