<%  
Dim SQLmp, rsmp
Dim Settore, CatNome1
Dim selCat, selSub, IDcat

selCat = Request("SettoreID")
selSub = Request("CategoriaID")
If selCat = "" AND selSub<>"" Then
	selCat = left(selSub, 3)
	SQLmp = "SELECT * FROM portaleIndice WHERE SettoreID<>'110' ORDER BY SettoreList, CatList"
Else
	SQLmp = "SELECT * FROM Settore WHERE SettoreID<>'110' ORDER BY SettoreList"
End If
%>
<!-- <table width="150" align="center" cellpadding="0" cellspacing="0"> -->
<%
Set rsmp = Server.CreateObject("ADODB.Recordset")
rsmp.Open SQLmp, Connection, adOpenKeyset, adLockOptimistic
Do While Not rsmp.EOF 
	If lang=2 Then
		Settore = rsmp("SettoreNome2")
	Else
		Settore = rsmp("SettoreNome1")
	End If
	If IDcat <> rsmp("SettoreID") Then
			Response.Write "<tr><td class=""menu""><img src=""/easyAdmin/images/piu.gif"" border=""0"">&nbsp;<a class='menulink' href='/easyPortal/index.asp?SettoreID="& rsmp("SettoreID")&"'>" & Settore &"</a></td></tr>"
			IDcat = rsmp("SettoreID")
	End If
	If selSub<>"" AND rsmp("SettoreID")=left(selSub,3) Then  ' &egrave; stata scelta la CatNome1
		If lang=2 Then
			CatNome1 = rsmp("CatNome2")
		Else
			CatNome1 = rsmp("CatNome1")
		End If
		Response.Write "<tr><td class='menu2'><a class='menulink' href='/easyPortal/index.asp?CategoriaID="& rsmp("CategoriaIDCampo")&"'>&nbsp;" & CatNome1 &"</td></tr>"
	End If
	rsmp.MoveNext
Loop
rsmp.Close
Set rsmp = Nothing 
%>
<!-- </table> -->
