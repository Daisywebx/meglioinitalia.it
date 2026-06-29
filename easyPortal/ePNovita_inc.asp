<% 
Dim novCol, novColW
Dim SQLnovita, rsNovita
Dim arrNovita
Dim totprod, skip, offset, count
Dim numPari
Dim NovID, NovAzienda, NovDescr
Dim NovSettore, NovIco
Dim NovIDsub
Dim arrdescr, arrdescrbreve, descrbreve
Dim contaword, wordmax
Dim strLink
Dim colCount, i
Dim mostraNovita

'If SchermoW<=800 Then
'	novCol = 2
'Else
'	novCol = 3
'End If
novcol=2
novColW = 100\novcol
mostraNovita = ePNovitaMax
Randomize

SQLnovita="SELECT TOP 50 Portale.PortaleID, Portale.POazienda, Portale.POdescr, Portale.POIco, Settore.SettoreNome1, Categoria.CatNome1, Categoria.CategoriaID, Portale.POcitta, Portale.POprov, Portale.POdatains"
SQLnovita=SQLnovita & " FROM (Settore RIGHT JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID) RIGHT JOIN (Portale LEFT JOIN PortalexCategoria ON Portale.PortaleID = PortalexCategoria.PortaleID) ON Categoria.CategoriaID = PortalexCategoria.CategoriaID"
'SQLnovita=SQLnovita & " WHERE POvisibile=True AND Portale.POok=True"
SQLnovita=SQLnovita & " WHERE POvisibile=True "
If request("IDcat")<>"" Then
	SQLnovita=SQLnovita & " AND left(Categoria.CategoriaID,3)=" & request("IDcat")
End If
SQLnovita = SQLnovita &  " ORDER BY POdatains DESC, Portale.PortaleID DESC"
'Response.Write(SQLnovita)
Set rsNovita = Server.CreateObject("ADODB.Recordset")
rsNovita.Open SQLnovita, Connection, adOpenKeyset, adLockOptimistic 

If request("IDcat")="" OR rsNovita.EOF  Then
	sottotitolo = "&sub1=Novita&sub2=+Nuovi iscritti"
Else
	sottotitolo = "&sub1="& rsNovita("SettoreNome1") &"&sub2=+Nuovi iscritti"
End If
%>
<!--#include virtual="/sottotit_inc.asp"-->
<table width="100%" align="center" cellpadding="2" cellspacing="4" id="NovColonne">
  <!-- <tr>
    <td colspan="<%'= novCol %>"><div class="box"><%'= LEvid1 %></div></td>
  </tr> -->
<%
IF rsNovita.EOF THEN
	rsNovita.Close
Else
	colCount = 0
	arrNovita = rsNovita.GetRows()
	rsNovita.Close
	' Display rsNovita Products
	totprod =  UBOUND( arrNovita, 2 ) + 1
	If totprod MOD 2 > 0 Then
		numPari = False
	Else
		numPari = True
	End If
	If request("IDcat")="" Then
		skip =  totprod  / mostraNovita 
	Else
		skip =  totprod  / (novcol*2)
	End If
	IF totprod <= mostraNovita THEN skip = 1
	FOR count = 0 TO totprod - 1 STEP skip
		colCount= colCount+1
		offset = RND * ( skip - 1 )
		NovID = arrNovita( 0, count + offset )
		NovAzienda = arrNovita( 1, count + offset )
		NovDescr = arrNovita( 2, count + offset )
		NovIco = arrNovita( 3, count + offset )
		NovSettore = arrNovita( 4, count + offset ) & "&raquo;" &  arrNovita( 5, count + offset )
		NovIDsub = arrNovita( 6, count + offset )
		strLink = "/easyPortal/ePCerca.asp?ID=" & NovID
		
		'*** DESCRIZIONE
		NovDescr = Trim(NovDescr)
		If Len(NovDescr)<4 OR ISNull(NovDescr) Then
			NovDescr = NovDescr & " ��� " 'corregge il campo incompleto per lo splittamento della traduzione
		End If
		arrdescr = split(NovDescr,"���")
		If lang = 2 And UBound(arrdescr)>1 Then
				NovDescr = arrdescr(1)
		Else
				NovDescr = arrdescr(0)
		End If
		'*** inizio descrizione breve
		descrbreve = ""
		If len(NovDescr)>1 Then
			arrdescrbreve= Split(NovDescr, " ")
			If UBound(arrdescrbreve)>10 Then
				wordmax = 10
			Else
				wordmax = UBound(arrdescrbreve)
			End If
			For contaword = 0 To wordmax 
				descrbreve = descrbreve & " " & arrdescrbreve(contaword)
			Next
			If wordmax=10 Then
				descrbreve = descrbreve & "... <a href="""& strLink&""">&raquo;</a>"
			End If
		End If
		descrbreve = descrbreve & "<br />" & arrNovita( 5, count + offset ) & " ( " & arrNovita( 6, count + offset )& " )"
		'*** fine descrizione breve
		%>
  <% If colCount=1 Then 'inizio riga %>
  <tr> 
    <% End If 'inizio riga%>
    <td width="<%= novColW %>%" valign="top" class="boxNovita">
      <!-- <div class="boxNovita" id="<%'= NovSchedaID %>"> -->
      <% IF len(Novico) > 5 THEN %> <div class="BoxIco"><a href="<%= strLink %>"><img src="<%= eSImgPerc %><%= Novico%>" alt="vedi scheda - see details" width="<%= ico %>"></a></div>
      <% END IF %> <p class="testo"><%
		Response.Write "<a href=""/easyPortal/ePCerca.asp?IDsub="& NovIDsub &""">" & NovSettore &"</a><br />"
%> <a  href="<%= strLink %>"><strong><%= NovAzienda %></strong></a> </p>
      <!-- <p><%'= descrbreve %></p> -->
      <!-- </div> -->
    </td>
    <% If colCount=NovCol Then %>
  </tr>
  <% colCount=0 %>
  <% End If %>
  <%	NEXT %>
  <%
END IF
Set rsNovita = Nothing

If colCount>0 AND colCount<3 Then
	For i = colCount to 3
		Response.Write "<TD>&nbsp;</TD>"
	Next
	Response.Write "</tr>"
End If
%>
</table>
