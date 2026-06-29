<%
Dim PrimaryID
Dim acrdFoto, acrdFotoZoom
Dim acrdFotoT, acrdSubT, acrdFotoD
Dim arrAccordion, totAccordion
Dim i_Accordion

SELECT CASE ModuloID
	Case 1
	PrimaryID = "PageID"
	modPercFile = eNImgPerc
	Case 2
	PrimaryID = "SchedaID"
	modPercFile = eSImgPerc
	Case 6
	PrimaryID = "EventiID"
	modPercFile = eEvImgPerc
END SELECT

selectSQL = " WHERE FotoGruppo = 9 AND FotoVisibile='1' AND FotoVisibile"& LangArea &"='1' AND FotoExtra."&PrimaryID & "=" & eval(PrimaryID)

SQL = " SELECT FotoExtraID, Foto, FotoM, FotoT"& LangArea&", FotoSubT"& LangArea &", FotoD"& LangArea &", FotoUrl, FotoDataInizio, FotoDataFine"
If lang<>LangPred Then
	SQL = SQL & " , FotoExtra.FotoT"&suffix(LangPred)&", FotoExtra.FotoD" & suffix(LangPred) & ", FotoSeo" & suffix(LangPred)
End If
SQL = SQL & " FROM FotoExtra"
If ModMap = True Then
	SQL = SQL & " LEFT JOIN MappaCoord ON FotoExtra.MappaCoordID = MappaCoord.MappaCoordID" 
End If
SQL = SQL & selectSQL & " ORDER BY FotoList"
'Response.Write(SQL)
'Response.End
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If not rs.EOF Then		'non riporto  i risultati negativi
  arrAccordion = rs.GetRows()
  totAccordion = ubound(arrAccordion, 2)
Else
  totAccordion = -1
End If
rs.close
Set rs = Nothing

If totAccordion>=0 Then
  'Response.Write("<div class=""heading""><h3>"& TitoloPagina&"</h3></div>")
  Response.Write("<div class=""accordion accordion-flush"" id=""accordion-"& eval(PrimaryID) &""">")
   
              
           
  For i_Accordion =0 to totAccordion
  	acrdFotoT = arrAccordion(3,i_Accordion)
	acrdFotoT = arrAccordion(3,i_Accordion)
	acrdSubT = arrAccordion(4,i_Accordion)
	acrdFotoD = arrAccordion(5,i_Accordion)
	If lang<>LangPred Then
	  If acrdFotoT="" OR IsNull(acrdFotoT) Then acrdFotoT = arrAccordion(9,i_Accordion)
	  If acrdSubT="" OR IsNull(acrdSubT) Then acrdSubT = arrAccordion(10,i_Accordion)
	  If acrdFotoD="" OR IsNull(acrdFotoD) Then acrdFotoD = arrAccordion(11,i_Accordion)
	End If
	acrdFoto = arrAccordion(2,i_Accordion)
	If acrdFoto<>"" Then 
		acrdFoto = modPercFile & "min/" & acrdFoto
		acrdFotoZoom = modPercFile & "zoom/" & replace(acrdFoto,"_m.","_z.")
	End If
  %>
  <div class="accordion-item">
		<h4 class="accordion-header">   
			<button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="#acrd_<%= i_Accordion %>" aria-expanded="<% If i_Accordion=0 Then %>true<% Else %>false<% End If %>" aria-controls="acrd_<%= i_Accordion %>">
				<%= acrdFotoT %>
			</button>
		</h4>
		<div id="acrd_<%= i_Accordion %>" class="accordion-collapse collapse <% If i_Accordion=0 Then %>show<% End If %>" data-bs-parent="#accordion-<%= eval(PrimaryID) %>">
			<div class="accordion-body">
				<% If acrdFoto<>"" Then %>
				<div class="accordion-img"><a data-fancybox="group-accordion" class="fancybox" data-fancybox-type="image" href="<%= acrdFotoZoom %>" target="_blank"><img src="<%= acrdFoto %>" class="img-fluid"></a></div>
				<% End If %>
				<% If acrdSubT<>"" Then %>
				<p><strong><%= acrdSubT %></strong></p>
				<% End If %>
				<p><%= acrdFotoD %></p>
			</div>
		</div>
	</div>
<!--//accordion-item-->
<% 
	Next
	Response.Write("</div><!-- //accordion--> ")
End If		'totAccordion
%>
