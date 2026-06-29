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
    If strCstCampi<>"" Then 
	  SQLcst = "SELECT " & strCstCampi
	  If lang<>langPred Then
		  SQLcst = SQLcst & ", " & replace(strCstCampi, LangArea, LangAreaPred)
	  End If
	  SQLcst = SQLcst & " FROM (CatCustom LEFT JOIN CatSchede ON CatCustom.SchedaID = CatSchede.SchedaID)"
	  SQLcst = SQLcst & " WHERE CatCustom.SchedaID=" & SchedaID
	  Set rsCst = Server.CreateObject("ADODB.Recordset")
	  'Response.Write(SQLcst)
	  'Response.End
	  rsCst.Open SQLcst, Connection
	  If not rsCst.EOF Then
		  For each CampoDB in rsCst.Fields
			  y = y+1	'escludo campo SchedaID
			  If y<=UBOUND(arrEti) Then	'mostro solo i campi con etichetta definita
				NomeCampo = CampoDB.Name
				NomeCampoPred = replace(NomeCampo, LangArea, LangAreaPred)
				ValCampo = CampoDB.Value
   				If left(NomeCampo,3)="Txt" AND Valcampo="" Then
				  ValCampo = rsCst(NomeCampoPred)
				End If
			   ' Response.Write(ValCampo & "-<br />")
				'Titolo di sezione
				If LCustomTitoli(yTitolo,1)=y AND LCustomTitoli(yTitolo,0)<>"" Then 'Titolo Settori	
				  %><h3><%= LCustomTitoli(yTitolo,0) %></h3>
	  <%
					contariga = 0 
					yTitolo = yTitolo + 1 
				End If
				If ValCampo<>"" AND ValCampo<>"0" AND ValCampo<>False Then	'escludo i campi False
					contariga = contariga + 1
					If (contariga MOD 2)<> 0 Then ' colore righe alternate
						bg = "bg1"
					Else
						bg = "bg2"
					End If
					'formattazioni specifiche
					If left(NomeCampo,3)="Bol" AND ValCampo = "1" Then ValCampo=etiSi
					ValCampo = LeggiArrNum(ValCampo)
					TipoInput()
					If TipoCampo="valuta" AND ValCampo<>"" AND Not IsNull(ValCampo) Then ValCampo = euro(ValCampo) & " &#8364;"
                    If TipoCampo<>"hidden" Then 
  '                  
					%>
					  <div class="row halfrow <%= bg %>"><%= FncLabelMostra(arrEti(y),"campo"&y) %>
						<div id="campo<%= y %>" class="campo <%= FrmColCampo %>"><%= ValCampo %><%'= TipoCampo %></div></div><!--row-->
					  <% 
					  End If
				End If	'ValCampo<>"" AND ValCampo<>False
			End If	'y>0 AND y<=UBOUND(arrEti)+1
		  Next 
	  End If
	  rsCst.Close
	  Set rsCst = Nothing 
	End If		'If strCstCampi<>"" Then 
End If 'opzTabCustom
%>
<div class="clear"></div>