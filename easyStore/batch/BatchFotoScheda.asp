<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!--#include virtual="/easyAdmin/function/fncUpload.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If  

Dim objFs
Dim NomeFotoOrig
Dim NomeFotoOrigFull, NomeFotoDestFull
Dim ProgressiveJpeg
Dim SQL, rs
Dim i
Dim arrRecord, TotRecord
Dim SchedaIDSel
Dim Cong
Dim PopolaCatSchede

'On Error Resume Next
Cong=" WHERE "

CategoriaID = Request("CategoriaID")
SchedaIDSel = Request("SchedaIDSel")
PopolaCatSchede = Request("p")

BackPage = "/easyStore/setup/GestStore.asp"
If CategoriaID<>"" Then BackPage = "/easyStore/setup/GestStore.asp?ico=ok&CategoriaID=" & CategoriaID
If SchedaIDSel<>"" Then BackPage = "/easyStore/SchedeVedi.asp?SchedaID=" & SchedaIDSel 
'SchedaIDSel = 75

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
SQL = "SELECT Foto, FotoExtraID, FotoList, FotoExtra.SchedaID"
SQL = SQL & " FROM FotoExtra INNER JOIN CatSchede ON FotoExtra.SchedaID=CatSchede.SchedaID"
If CategoriaID<>"" Then
	SQL = SQL & Cong &" CategoriaID='"& CategoriaID &"'"
	Cong = " AND "
End If
If SchedaIDSel<>"" Then 
	SQL = SQL & Cong & "FotoExtra.SchedaID=" & SchedaIDSel
End If
'SQL = SQL & " AND FotoExtra.SchedaID=3171"
'Response.Write(SQL & "<br />")
'Response.end
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection
arrRecord = rs.GetRows()
TotRecord = cint(Ubound(arrRecord,2))
rs.close
Set rs = Nothing

Set objFs = Server.CreateObject("Scripting.FileSystemObject")
For i=0 To TotRecord
	If arrRecord(0,i)<>"" Then
		NomeFotoOrig = arrRecord(0,i)
		'Response.Write(NomeFotoOrig & "<br>")
		If BolEsisteImg(eSImgPerc & NomeFotoOrig)=True Then
			NomeFotoDestFull = Server.MapPath(eSImgPerc & NomeFotoOrig)
			If PopolaCatSchede = "catschede" Then	' Popolo Catschede da fotoExtra 
				'If objFs.FileExists(NomeFotoDestFull) Then 
					FileRedim NomeFotoDestFull, SliderCst1W, SliderCst1H, 0, 0
					SQL = "UPDATE CatSchede SET SchFoto='"& NomeFotoOrig &"' WHERE SchedaID=" & arrRecord(3,i) 
					'Response.Write(SQL & "<br>")
					Connection.Execute SQL
				'End If
			Else '''*** Ricreo / Ridimensiono Foto Extra Da zoom 
				NomeFotoOrigFull = Server.MapPath(eSImgPerc & "zoom/"& replace(NomeFotoOrig,".","_z."))
				If objFs.FileExists(NomeFotoOrigFull) Then 
					If objFs.FileExists(NomeFotoDestFull) Then 
						objFs.DeleteFile NomeFotoDestFull
					End If
					objFs.CopyFile NomeFotoOrigFull, NomeFotoDestFull
					FileRedim NomeFotoDestFull, SliderCst1W, SliderCst1H, 0, 0
					
					FileParam NomeFotoDestFull, 0
					'Response.Write("<br />Creato: " & NomeFotoDestFull & "<br>")
					'Response.Write(SliderCst1W & "//" & SliderCst1H& "<br>")
					'Response.End
					SQL = "UPDATE FotoExtra SET FotoW="& FotoW &", FotoH="& FotoH &" WHERE FotoExtraID=" & arrRecord(1,i)
					Connection.Execute SQL
				End If
			End If	''PopolaCatSchede
		Else	'''NomeFotoOrig
			Response.Write("<br />Fallito: " & NomeFotoOrigFull )
		End If ' NomeFotoOrig<>"" 
	End If
	'If i MOD 1000 = 0 Then Response.Flush()
Next	


Set objFs = Nothing
Connection.Close
Set Connection = Nothing

If err Then 
	Response.Write(Err.Description & "<br />")
Else
	Response.redirect backPage
%>
<div class="text-right mb-3"><a href="<%= backPage %>" class="btn btn-light"><%= btnBack %></a></div>
<%
End IF
%>
