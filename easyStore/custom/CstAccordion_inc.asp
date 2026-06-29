<!--#include virtual="/easyStore/custom/CstCnf.asp"-->
<% 
'on error resume next
If opzTabCustom = True Then 
	Function LeggiArrNum(val)
		Dim i
		TipoInput()
		If TipoCampo="Select" Then
			For i=0 to Ubound(arrValori,2)
			  If cint(arrValori(0,i))=cint(val) Then
				LeggiArrNum = arrValori(1,i)
			  	Exit for
			  End If
			Next
		Else
			LeggiArrNum = val
		End If	
	End Function

    Dim CampoDB
    Dim NomeCampo, NomeCampoPred, ValCampo, TipoCampo
    Dim SQLcst, rsCst
    
    yTitolo = 0
    y = -1
    
    SQLcst = "SELECT " & strCstCampi
	If lang<>langPred Then
		SQLcst = SQLcst & ", " & replace(strCstCampi, LangArea, LangAreaPred)
	End If
    SQLcst = SQLcst & " FROM (CatSchede LEFT JOIN CatCustom ON CatSchede.SchedaID = CatCustom.SchedaID)"
	SQLcst = SQLcst & " WHERE CatSchede.SchedaID=" & SchedaID
    Set rsCst = Server.CreateObject("ADODB.Recordset")
    'Response.Write(SQLcst)
    'Response.End
    rsCst.Open SQLcst, Connection
    If not rsCst.EOF Then
	  '*** Tab
        %>
        <div id="accordion">
        <% 
        contariga = 0
        For each CampoDB in rsCst.Fields
            
            NomeCampo = CampoDB.Name
            NomeCampoPred = replace(NomeCampo, LangArea, LangAreaPred)
            ValCampo = CampoDB.Value
            If ValCampo="" Then ValCampo = Trim(rsCst(NomeCampoPred))
            'If ValCampo<>"" AND ValCampo<>"0" AND ValCampo<>False Then	'escludo i campi False
            contariga = contariga + 1
            If contariga<=UBOUND(arrEti)+1 Then 
                'valori predeterminati
                If ValCampo = True Then ValCampo = etiSi
                ValCampo = LeggiArrNum(ValCampo)
                %>
                <div class="card">
                    <% If ValCampo<>"" Then %>
                    <div class="card-header" id="heading<%= contariga %>">
                        <h5 class="mb-1">
                        <button class="btn btn-link" data-bs-toggle="collapse" data-bs-target="#collapse<%= contariga %>" aria-expanded="true" aria-controls="collapse<%= contariga %>">
                        <%= arrEti(contariga-1) %>
                        </button>
                        </h5>
                    </div>
                    <div id="collapse<%= contariga %>" class="collapse" aria-labelledby="headingOne" data-parent="#accordion">
                        <div class="card-body">
                            <%= ValCampo %>
                        </div>
                    </div>
                <% End If %>
                </div>
                <%
            Else
                Exit For
            End If
        Next
    End If
    rsCst.Close
    Set rsCst = Nothing 
%>
</div>
<div class="clear"></div>
<% End If 'opzTabCustom %>