<!--#include virtual="/easyStore/custom/CstCnf.asp"-->
<% 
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
<ul id="myTabs" class="nav nav-tabs">
  <% For i = 0 to UBOUND(arrEti) 
  	If rsCst(i)<>"" Then %>
  <li <% If i=0 Then %>class="active"<% End If %>><a data-bs-toggle="tab" href="#tabinfo-<%= i + 1 %>"><%= arrEti(i) %></a></li>
  <% 
  	End If
  Next %>
  <% If opzAllegati>0 AND SchAllegatiTot>0 Then %>
  <li><a data-bs-toggle="tab" href="#allegati">Allegati</a></li>
  <% End If %>
</ul>
<div class="tab-content">
  <%
        contariga = 0
		For each CampoDB in rsCst.Fields
            y = y + 1	
            If y<=UBOUND(arrEti) Then	'mostro solo i campi con etichetta definita
              NomeCampo = CampoDB.Name
			  NomeCampoPred = replace(NomeCampo, LangArea, LangAreaPred)
              ValCampo = CampoDB.Value
			  If ValCampo="" Then ValCampo = rsCst(NomeCampoPred)
              'If ValCampo<>"" AND ValCampo<>"0" AND ValCampo<>False Then	'escludo i campi False
			  contariga = contariga + 1

			  'formattazioni specifiche
			  If ValCampo = True Then ValCampo = etiSi
			  ValCampo = LeggiArrNum(ValCampo)

%>
  <div id="tabinfo-<%= contariga %>" class="tab-pane fade <% If contariga=1 Then %>in active<% End If %>"><%= ValCampo %> </div>
  <!-- //tabinfo-->
  <% 
              'End If	'ValCampo<>"" AND ValCampo<>False
          End If	'y>0 AND y<=UBOUND(arrEti)+1
        Next 
		  %>
  <% If opzAllegati>0 AND SchAllegatiTot>0 Then %>
  <div id="allegati" class="tab-pane fade"> 
   <%  CreaSezioneAllegati SchedaID, 2  %>
    <% End If %>
  </div>
  <!-- //allegati--> 
</div>
<!-- //tab-content -->
<%
    End If
    rsCst.Close
    Set rsCst = Nothing 
End If 'opzTabCustom
%>
<div class="clear"></div>
