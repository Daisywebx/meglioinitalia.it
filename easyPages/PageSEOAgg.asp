<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncAdmin.asp"-->
<%
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/entra"
End If 

ModuloID = 1

TitoloPagina = EtiKeywords
ConnectionApri()
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= TitoloPagina %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
<%
Dim AnagraficaID, TipoAnagrafica
Dim TitoloPred
Dim MenuTit, Titolo, MetaDescr, Keywords, UrlRewrite
Dim sottotitolo, occhiello
Dim SQL, rs
Dim strSQL
Dim conta, i
Dim ParamBack

ReDim Titolo(LangMax)
ReDim MenuTit(LangMax)
Redim MetaDescr(LangMax)
Redim Keywords(LangMax)
Redim URLRewrite(LangMax)
Redim sottotitolo(LangMax)
Redim occhiello(LangMax)

errore = 0
strSQL = ""

PageID = FixNumInt(Request.Form("PageID"),0)
ActiveLang = FixNumInt(Request.Form("ActiveLang"),ActiveLang)
If cint(TipoUtente)>=Redazione Then
	AnagraficaID = FixNumInt(Request("AnagraficaID"),0)
End If
For i=1 to LangMax
	If Eval("lang"&i)=True Then
		Titolo(i) = Fixtesto(Request("titolo"& i))
		MenuTit(i) = Fixtesto(Request("MenuTit"& i))
		MetaDescr(i) = Fixtesto(Request("MetaDescr"&i))
		keywords(i) = Fixtesto(Request("keywords" & i))
		URLRewrite(i) = CreaSlug(Request("URLRewrite" & i))
		sottotitolo(i) = Fixtesto(Request("sottotitolo"& i)) 
		occhiello(i) = Fixtesto(Request("occhiello"& i))

		If keywords(i)<>"" Then 
			CleanInputVuoti keywords(i), ","
			keywords(i) = replace(keywords(i), ",", " | ")
		End If
		If MetaDescr(i)<>"" Then 
			CleanInputVuoti MetaDescr(i), ","
			MetaDescr(i) = replace(MetaDescr(i), ",", " | ")
		End If	
	End If
Next		
ParamBack = Request("Paramback")



'*** backpage
backpage = "/easyPages/PageSEOMod.asp"
If ParamBack<>"" Then
	If Instr(ParamBack,"back=key")>0 Then
		backpage = "/easyTop/SEORiepilogo.asp?mod=1&" & ParamBack & "&lang=" & ActiveLang
	Else
		backpage = backpage & "?" & ParamBack
	End If
	backpage = backpage &"&PageID=" & PageID
Else
	backpage = backpage &"?pageid=" & PageID
End If

'**** verifica dati obbligatori
azione = "verifica"
If PageID="" Then 
	errorform "Errore tecnico. Per favore torna indietro e prova a ripetere l'invio dei dati", backpage
End If

TitoloPred = Titolo(LangPred)
If TitoloPred = "" Then
	errorform "Occorre indicare un titolo nella lingua predefinita ("& ltxt(LangPred) &")", backpage
Else 
	TitoloPred = Left(TitoloPred,50)
End If
TitoloPred = Left(FixTesto(Titolo(LangPred)),100)
TitoloPred = replace(TitoloPred,"""","&#8221;")

'*** integrazione/pulizia dati
If AnagraficaID="" OR IsNull(AnagraficaID) Then
	AnagraficaID = IDutente
End If

For i=1 to LangMax
	If Eval("lang"&i)=True Then
		Titolo(i) = replace(Titolo(i),"""","&#8221;")
		If Titolo(i) = "" Then
			Titolo(i) = TitoloPred
		Else
			Titolo(i) = Left(FixTesto(Titolo(i)),100)
		End If
		MenuTit(i) = replace(MenuTit(i),"""","&#8221;")
		If MenuTit(i) = "" Then
			MenuTit(i) = Left(Titolo(i),50)
		Else
			MenuTit(i) = Left(FixTesto(MenuTit(i)),50)
		End If
		If sottotitolo(i) <> "" Then
			sottotitolo(i) = replace(sottotitolo(i),vbcrlf,"§", 1, -1, 0)
			sottotitolo(i) = Left(RemoveHtmlTag(sottotitolo(i)),250)
			sottotitolo(i) = replace(sottotitolo(i),"§","<br>", 1, -1, 0)
		End If
		If occhiello(i) <> "" Then
			occhiello(i) = replace(occhiello(i),vbcrlf,"§", 1, -1, 0)
			occhiello(i) = Left(RemoveHtmlTag(occhiello(i)),250)
			occhiello(i) = replace(occhiello(i),"§","<br>", 1, -1, 0)
		End If
		If keywords(i)<>"" Then 
			keywords(i) = Left(keywords(i),300)
		Else
			keywords(i) = ""
		End If
		If MetaDescr(i)<>"" Then 
			MetaDescr(i) = RemoveHtmlTag(MetaDescr(i))
			MetaDescr(i) = Left(MetaDescr(i),600)
		Else
			MetaDescr(i) = ""
		End If
		If URLRewrite(i) = "" Then
			URLRewrite(i) = CreaSlug(Titolo(i))
		Else
			URLRewrite(i) = CreaSlug(URLRewrite(i))
		End If
	End If
Next

If errore=0 Then
	'***Aggiorno dati (solo modifica)
	SQL = "UPDATE Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID SET "
	For i=1 to LangMax
		If Eval("lang"&i)=True Then
			strSQL = strSQL & ", Titolo"& suffix(i) &"='" & Titolo(i) & "'"
			strSQL = strSQL & ", sottotitolo"& suffix(i) &"='" & sottotitolo(i) & "'"
			strSQL = strSQL & ", occhiello"& suffix(i) &"='" & occhiello(i) & "'"
			strSQL = strSQL & ", Titolo"& suffix(i) &"='" & Titolo(i) & "'"
			strSQL = strSQL & ", MenuTit"& suffix(i) &"='" & MenuTit(i) & "'"
			strSQL = strSQL & ", MetaDescr"& suffix(i) &"='" & MetaDescr(i) & "'"
			strSQL = strSQL & ", keywords"& suffix(i) &"='" & keywords(i) & "'"
			strSQL = strSQL & ", URLRewrite"& suffix(i) &"='" & URLRewrite(i) & "'"
		End If
	Next
	strSQL = right(strSQL,(len(strSQL)-1))
	SQL = SQL & strSQL & " WHERE Pages.PageID="& PageID
'	Response.Write(SQL)
'	Response.End
	Connection.Execute SQL
	
	'***Aggiorna Menu (Pages collegate)
	strSQL = ""
	SQL = "UPDATE Menu SET "
	For i=1 to LangMax
		If Eval("lang"&i)=True Then
			strSQL = strSQL & ", Menulang_"& l(i) &"='" & MenuTit(i) & "'"
		End If
	Next
	strSQL = right(strSQL,(len(strSQL)-1))
	SQL = SQL & strSQL & " WHERE MenuPageID="& PageID
	Connection.Execute SQL
End If
ConnectionChiudi()


If errore = 0 Then
	Response.Redirect backpage & "&save=1"
End If
%>
    <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
