<% 
If opzTabCustom = True Then 
	Dim arrRecordCst, TotRecordCst
	Dim SQLcst, rsCst
	Dim i_cst
	
	SQLcst = "SELECT `RigaEti"& LangArea &"`, `RigaVal"& LangArea &"` FROM `tblcustomrighe` WHERE SchedaID="& SchedaID & " ORDER BY RigaList"
	Set rsCst = Server.CreateObject("ADODB.Recordset")
	rsCst.Open SQLcst, Connection
   	If not rsCst.Eof Then
		arrRecordCst = rsCst.GetRows()
		TotRecordCst = ubound(arrRecordCst, 2)
	Else
		TotRecordCst = -1
	End If
	rsCst.Close
    Set rsCst = Nothing 

    For i_cst=0 To TotRecordCst      
'	  If (i_cst MOD 2)<> 0 Then ' colore righe alternate
'		  bg = "bg2"
'	  Else
'		  bg = "bg1"
'	  End If
	  If arrRecordCst(1,i_cst)<>"" Then
		%>
        <div class="row">
          <label class="col-sm-4"><%= arrRecordCst(0,i_cst) %></label>
          <div class="col-sm-8"><strong><%= arrRecordCst(1,i_cst) %></strong></div>
        </div>
        <!--row-->
        <% 
	  End If			'arrRecordCst(1,i_cst)<>""
	Next 
End If 'opzTabCustom
%>
<div class="clear"></div>
