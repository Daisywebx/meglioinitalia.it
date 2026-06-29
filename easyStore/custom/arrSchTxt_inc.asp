<% 
Dim arrSchTxt1, totSchTxt1
Dim arrSchTxt2, totSchTxt2
Dim SQLtxt, rsTxt
Dim i_txt

Set rsTxt = Server.CreateObject("ADODB.Recordset") 
If IsArrayEmpty(Session("arrSchTxt1"))=True OR TipoUtente>=0 Then
	SQLtxt = "SELECT ID, Nome"& langAreaPred &" FROM TblSchTxt1"
	SQLtxt = SQLtxt & " ORDER BY list, nome" & langAreaPred
'	Response.Write(SQLtxt & "*****")
'	Response.End
	rsTxt.Open SQLtxt, Connection, adOpenStatic, adLockReadOnly   
	If not rsTxt.EOF Then
		arrSchTxt1 = rsTxt.GetRows()
		totSchTxt1 = cint(Ubound(arrSchTxt1,2))
	Else
		totSchTxt1 = -1
	End If
	rsTxt.Close
	Session("arrSchTxt1")= arrSchTxt1
Else
	arrSchTxt1 = Session("arrSchTxt1")
End If 

'If IsArrayEmpty(Session("arrSchTxt2"))=True OR TipoUtente>=0 Then
'	SQLtxt = "SELECT ID, Nome"& langAreaPred &" FROM TblSchTxt2"
'	SQLtxt = SQLtxt & " ORDER BY list, nome" & langAreaPred
'	rsTxt.Open SQLtxt, Connection, adOpenStatic, adLockReadOnly   
'	If not rsTxt.EOF Then
'		arrSchTxt2 = rsTxt.GetRows()
'		totSchTxt2 = cint(Ubound(arrSchTxt2,2))
'	Else
'		totSchTxt2 = -1
'	End If
'	rsTxt.Close
''	Response.Write(Totmarche & "*****")
''	Response.End
'	Session("arrSchTxt2")= arrSchTxt2
'Else
'	arrSchTxt2 = Session("arrSchTxt2")
'End If 

Set rsTxt = Nothing
%>