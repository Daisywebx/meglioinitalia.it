<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<%
'***REV. Silvia 2020-08-11

If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If
'**** Revisione 28/10/2015
Dim SQL, rs
Dim valCampo, campo, NewValCampo
Dim strLink
Dim Paramback
Dim back

PageID = FixNumInt(Request("PageID"),0)
If PageID=0 Then PageID = FixNumInt(Request("ID"),0)
campo = Request("campo")
valCampo = Request("v")  'stato attuale del campo (da modificare)
back = Request("back")
Paramback = ParamPagina(Request.QueryString, "campo")
Paramback = ParamPagina(Paramback, "v")
Paramback = right(Paramback, (len(Paramback)-1))

If PageID>0 Then
	If valCampo="True" OR valcampo="1" Then
		NewValCampo = "0"
	Else
		NewValCampo = "1"
	End If
	 
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	SQL = "UPDATE Pages SET "& campo& "='"& NewValCampo &"', DataMod=Now()"
	If campo="riservato" Then
		SQL = SQL & ", RiservatoTipo=" & eNUtenteRis
	End If
	SQL = SQL & " WHERE PageID=" & PageID
	Connection.Execute SQL 
	'Response.Write(SQL)
	'***visilit�/riservato per subordinate
	If campo="riservato" OR campo="visibile" Then
		SQL = "UPDATE Pages SET "& campo& "='"& NewValCampo &"' WHERE MenuParent=" & PageID & " OR  MenuParent2=" & PageID 
		Connection.Execute SQL 
		'Response.Write(SQL & "<br>")
	End If
	Set rs = Nothing
	ConnectionChiudi()
End If

BackPage = "/easyPages/PagesElenco.asp?" & Paramback & "#" & PageID
If back = "pub" Then  BackPage = "/easyPages/Page.asp?pageid=" & PageID
If err=0 Then Response.Redirect BackPage
%>