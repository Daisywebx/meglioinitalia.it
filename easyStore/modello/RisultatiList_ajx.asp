<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<% 
Dim SchNome, SchCod
Dim SchDescr
Dim SchColore
Dim MostraPrezzo, Prezzo, Sconto
Dim TotProdotti
Dim intestazione 'intestazione di tabella (SchProdotti_inc.asp)
Dim stile, stilebox, bg
Dim ordina, OrdinaSQL
Dim Disponibilita
'
Dim ModelloIDsel
Dim SchedaID, ProdottoID
Dim miniatura
Dim SQL, rs, SelectSQL
Dim arrModelli, totModelli
Dim i_modello
Dim strPaginaz
Dim pg, pgtot, MinPage, MaxPage
Dim evid, promo

ModelloIDsel = FixNumInt(request("ModelloID"),0)
pg = FixNumInt( Request( "pg" ) ,1)
'*** FILTRO/RICERCA
SelectSQL = SelectSQL & " WHERE CatSchede.SchVisibile=True"
If eSUtenteSchedeRis>TipoUtente Then
	SelectSQL = SelectSQL & " AND CatSchede.SchRiservato=" & strFalse
End If

SelectSQL = SelectSQL & " AND CatSchedexModelli.ModelloID=" & ModelloIDsel
strPaginaz = strPaginaz & "&ModelloID=" & ModelloIDsel

'*** ordina
If ordina<>"" Then
	strPaginaz = strPaginaz & "&ordina=" & ordina
	OrdinaSQL = " ORDER BY " & ordina
Else
  OrdinaSQL = " ORDER BY SchList, VarNome" & LangArea &", SchNome" &LangArea   
End If

Set rs = Server.CreateObject("ADODB.Recordset")
'***Conteggio schede
SQL = "SELECT COUNT(CatSchede.SchedaID) as conta"
SQL = SQL & " FROM (((CatSchede LEFT JOIN Varianti ON CatSchede.VariantiID = Varianti.VariantiID) LEFT JOIN (Categoria LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID) ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID) LEFT JOIN CatSchedexModelli ON CatSchede.SchedaID = CatSchedexModelli.SchedaID"
SQL = SQL & SelectSQL
'Response.Write(SQL & "<br />")
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If rs.EOF Then
	TotProdotti  = 0
Else
	TotProdotti  = cint(rs("conta"))
End If
rs.close
'If TipoUtente=100 Then Response.write SQL & "<br />"
'Response.End
'******** Inizio selezione prodotti
SQL = "SELECT CatSchede.SchedaID, CatSchede.SchFotoM, CatSchede.SchCod, CatSchede.SchNome"&LangArea&", CatSchede.SchDescr"&LangArea & ", CatSchede.SchColore"&LangArea&", SchEvid1, SchEvid2"
If lang<>LangPred Then
	SQL = SQL & ", CatSchede.SchNome"&LangPred&", CatSchede.SchDescr"&LangPred & ", CatSchede.SchColore"&LangPred
End If
SQL = SQL & ", CatSchede.CategoriaID, Categoria.CatNome"&LangArea&", Settore.SettoreNome"&LangArea
SQL = SQL & ", CatSchede.VariantiID, Varianti.VarNome" & LangArea
'*** Righe prodotto
SQL = SQL & ", ProdottoID, CatSchede.SchPrezzo AS PrezzoMinimo, SchRigheTot , CatSchede.SchSconto, CatProdotti.ProdNum1"
SQL = SQL & " FROM (((CatSchede LEFT JOIN Varianti ON CatSchede.VariantiID = Varianti.VariantiID) LEFT JOIN (Categoria LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID) ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID) LEFT JOIN CatSchedexModelli ON CatSchede.SchedaID = CatSchedexModelli.SchedaID"
SQL = SQL & SelectSQL
SQL = SQL & " GROUP BY CatSchede.SchedaID"', CatSchede.SchFotoM, CatSchede.SchCod, CatSchede.SchNome"&LangArea&", CatSchede.SchDescr"&LangArea & ", CatSchede.SchColore"&LangArea&", SchEvid1, SchEvid2, CatSchede.CategoriaID, Categoria.CatNome"&LangArea&", Settore.SettoreNome"&LangArea &", CatSchede.VariantiID, Varianti.VarNome" & LangArea &", ProdSconto,  ProdNum1, SchList"
SQL = SQL & OrdinaSQL
SQL = SQL & " LIMIT " & (StorePaging*(pg-1))& ", " & StorePaging

'Response.write SQL
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 

'***Paginaz
pgTot = TotProdotti \ StorePaging
If TotProdotti MOD StorePaging>0 Then pgTot = pgTot + 1

MinPage = (pg-2) 
If MinPage<=0 Then MinPage=1
MaxPage = pg+2
If MaxPage>pgTot Then MaxPage=pgTot
BreadcrumbStoreMostra()

If TotProdotti=0 Then 
	rs.close
	Response.Write("<br /><br /><p class=""evidenza"">Nessun risultato per la ricerca effettuata<p>")
Else '*** Elenco prodotti 
	Do While not rs.EOF AND BoxConta < StorePaging
		BoxConta = BoxConta + 1
		If (BoxConta MOD 2)<> 0 Then ' colore righe alternate
			bg = "bg2"
		Else
			bg = "bg1"
		End If
		SchedaID = rs("SchedaID")
		SchNome = rs("SchNome"& LangArea)
		If (SchNome="" OR IsNull(SchNome)) AND lang<>LangPred Then SchNome = rs("SchNome"& LangPred)
		If SchCodVedi= True Then
			SchNome = rs(Ucase("SchCod")) & " " & SchNome
		End If	
		SchDescr = Trim(rs("SchDescr"&LangArea))
		If (SchDescr="" OR IsNull(SchDescr)) AND lang<>LangPred Then SchDescr = rs("SchDescr"& LangPred)
		If lang<>LangPred AND SchDescr="" Then
			SchDescr = rs("SchDescr"& LangPred)
		End If	
		SchDescr = FncDescrBreve(SchDescr,8)
		CategoriaNome = rs("CatNome"& LangArea)
		SettoreNome = rs("SettoreNome"& LangArea)
		CategoriaID = rs("CategoriaID")
		SchColore = rs("SchColore"& LangArea)
		If (SchColore="" OR IsNull(SchColore)) AND lang<>LangPred Then SchColore = rs("SchColore"& LangPred)
		Prezzo = rs("PrezzoMinimo")
		Sconto = rs("ProdSconto")
		Disponibilita = rs("ProdNum1")
		If Prezzo=0 Then
			MostraPrezzo = False
		Else
			MostraPrezzo = True
		End If
		If TipoUtente>=eSUtentePrezzoVedi Then 
			MostraPrezzo=True
		Else
			MostraPrezzo = False
		End If
		SchRigheTot  = rs("SchRigheTot")
		ProdottoID = rs("ProdottoID")
		miniatura = rs("SchFotoM")
		
		If IsNull(miniatura) Then
			miniatura = NoFotoStore
		Else
			miniatura = BoxIcoPerc & miniatura
		End If

		If ModURLRewrite = True Then
			boxLink = CreaLinkStore( CategoriaNome, CategoriaID, pg, SchNome, SchedaID, lang ) 
			If strPaginaz<>"" Then boxLink = boxLink & "?" & right(strPaginaz,len(strPaginaz)-1)
		Else
			boxLink = "/easyStore/SchedeVedi.asp?SchedaID=" & SchedaID 
			If strPaginaz<>"" Then boxLink = boxLink & strPaginaz
			If pg>1 Then boxLink = boxLink  &"&pg=" & pg
		End If 'ModURLRewrite
		stile = CatalogoIndex
%>
<div class="<%= stile %>">
  <% If evid<>"1" Then %>
  	 <% If rs("SchEvid1")=True Then %><div class="iconew"></div><% End If %>
  <% End If 'evid<>"1"%>
  <% If promo<>"1" Then %>
  	<% If rs("SchEvid2")=True Then %><div class="icopromo"></div><% End If %>
  <% End If %>
  <% If miniatura<>"" Then %>
  <div class="<%= stile %>ico"><a href="<%= boxLink %>"><img src="<%= EsisteImg(miniatura) %>" alt="<%= SchNome %>" title="<%= SchNome %>"  /></a></div>
  <% End If 'miniatura %>
  <div class="<%= stile %>titolo"><a href="<%= boxLink %>"><%= SchNome %></a></div>
  <div class="<%= stile %>testo"> <a href="<%= boxLink %>"><%= SchDescr %></a></div>
  <% If Mostraprezzo=True Then %>
  <% If SchRigheTot =1 OR (SchPrezzoVedi = True AND ProdPrezzoVedi = False) Then %>
  <div class="prezzo">
    <% If Sconto>0 Then %>
    <!--<span class="barrato">listino &#8364;&nbsp;<b><%'= Euro(Prezzo) %></b></span><br />-->
    <span>scontato <b>&#8364; <%= Euro(Prezzo-(Prezzo*Sconto)/100) %></b></span>
    <% Else 'Sconto = 0  %>
    <% If Prezzo<>"" Then %>
    <span><a href="<%= boxLink %>"><b>&#8364;&nbsp;<%= Euro(Prezzo)%></b></a></span>
    <% End If 'Prezzo %>
    <% End If 'Sconto %>
    <% If ModCommerce=9999 AND (CommerceStop=False OR TipoUtente=100) AND TipoUtente>=eSUtenteCart Then %>
    <form action="/easyCommerce/CartAgg.asp" method="post" name="scompra<%= ProdottoID %>" id="scompra<%= ProdottoID %>">
      <input name="GoBack" type="hidden" value="<%= ThisPage %>" />
      <input name="ProdottoID" type="hidden" value="<%= ProdottoID %>" />
      <input name="cid" type="hidden" value="<%= CategoriaID %>" />
      <a href="javascript:document.scompra<%= ProdottoID %>.submit()" onclick="javascript:document.scompra<%= ProdottoID %>.submit(); return false;"><img src="/easyCommerce/images/cart.gif" alt="<%= LCompra %>" title="<%= LCompra %>" width="16" height="16" align="left" /></a>
    </form>
    <% End If 'ModCommerce %>
  </div>
  <% If Disponibilita<>0 Then %>
  <div class="verifica"> <a href="<%= boxLink %>"> <%= ProdNum1Label(Disponibilita)  %> </a> </div>
  <% End If %>
  <% Else 'SchRigheTot  %>
  <% If SchRigheTot <>"" OR IsNull(SchRigheTot )=False Then %>
  <button class="btn btn-primary" onClick="goToURL('parent','<%= boxLink %>#compra');return false"><%= etiPrezzo %> e disponibilità</button>
  <% End If %>
  <% End If 'SchRigheTot  %>
  <% End If 'prezzo>0%>
  <div class="clear"></div>
</div>
<%	
	rs.MoveNext 
	Loop 
	rs.Close
	Response.Write "<div class=""clear""></div>"

	If TotProdotti>5 Then 
		BreadcrumbStoreMostra()
	End If 'TotProdotti>5
End If ' TotProdotti>0
Set rs = Nothing
%>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->
