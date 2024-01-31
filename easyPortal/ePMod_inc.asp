<% 
Dim PortaleID, POTipo
Dim MappaCoordID, AnagraficaID
Dim CategoriaCanc
Dim POazienda, POdescr, POurl, POemail(5)
Dim PoIndirizzo, POcap, POcitta, POprov
Dim POtel(3), POfax
Dim POvisibile, POevid
Dim POdataPub
Dim PObool(3)
Dim SQL, rs
Dim Nick
Dim approva
Dim conta
Dim arrCategoria, totCategoria
Dim arrRegioniSel, arrValoriTxt, val
Dim strCategoriaCOD
Dim arrNazione, totNazione
Dim totProv
Dim i, i_txt, bmk

arrProv = CreaArrayProv("")
arrNazione = CreaArrayNazioni("")
arrRegioni = CreaArrayRegione("")
'Redim CategoriaID(3)
PortaleID = Request("ID")
ParamBack = ParamPagina(Request.QueryString, "ID")
If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "")

''** Li definisco qui per pescare da MQL con l'elenco delle dategorie
strTrue="'1'"
strFalse="'0'"

If Request("error")=1 Then
	azione = "correggi"
Else
	If PortaleID = "" Then
		azione = "inserisci"
		POTipo = 4
	Else
		azione = "modifica"
	End If
End If

MappaCoordID = 0
If azione="modifica" Then
	SQL = "SELECT Portale.*, Categoria.CategoriaCOD, Concat_ws(' ', Anagrafica.Azienda, Anagrafica.Nome,  Anagrafica.Cognome ) as nick, TblRelazioni.MappaCoordID"
	SQL = SQL & " FROM (((Portale LEFT JOIN portalexcategoria ON Portale.PortaleID = portalexcategoria.PortaleID) LEFT JOIN categoria ON portalexcategoria.CategoriaID = Categoria.CategoriaID) LEFT JOIN Anagrafica ON Portale.AnagraficaID=Anagrafica.AnagraficaID) LEFT JOIN tblrelazioni ON Portale.PortaleID=TblRelazioni.PortaleID"
	SQL = SQL & " WHERE Portale.PortaleID = " & PortaleID & " GROUP BY Portale.PortaleID"
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection
	'Response.Write(SQL)
	If not rs.EOF Then
		POTipo = FixNumInt(rs("POTipo"),1)
    arrRegioniSel = rs("arrRegioni")
		CategoriaCOD = rs("CategoriaCOD")
		POazienda = rs("POazienda")
		POdescr = rs("POdescr")
		POurl = rs("POurl")
		For i = 1 to 5
			POemail(i) = rs("POemail"&i)
		Next
		PoIndirizzo = rs("PoIndirizzo")
		POcap = rs("POcap")
		POcitta = rs("POcitta")
		POProv = rs("POprov")
		For i = 1 to 3
			POtel(i) = rs("POtel"&i)
			PObool(i) = rs("PObool"&i)
		Next
		POfax = rs("POfax")
		AnagraficaID = rs("AnagraficaID")
		nick = rs("nick")
		POevid = rs("POevid1")
		POvisibile = rs("POvisibile")
		POdataPub = rs("POdataPub")
		MappaCoordID = rs("MappaCoordID")
		rs.Close
		
'		SQL = "SELECT * FROM PortalexCategoria WHERE PortaleID=" & PortaleID & " ORDER BY ID"
'		rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic
'		If not rs.EOF Then
'			For i = 1 to rs.RecordCount
'				CategoriaID(i)= rs("CategoriaID")
'				rs.MoveNext
'			Next
'		End If
'		rs.Close
		'''*****  Categorie multiple
		'suffix(LangAreaPred) = "_it"
		If CnfPortalCategorieMulti = True Then
			SQL = "SELECT PortalexCategoria.ID, PortalexCategoria.CategoriaID, Categoria.CatNome"& LangAreaPred &", Settore.SettoreNome"& LangAreaPred & ", PortalexCategoria.SubcatID, SottoCategoria.SubcatNome" & LangAreaPred & ", Categoria.CategoriaCOD"
			SQL = SQL & " FROM ((PortalexCategoria LEFT JOIN Categoria ON PortalexCategoria.CategoriaID = Categoria.CategoriaID) LEFT JOIN Settore ON Categoria.SettoreID = Settore.SettoreID)"
			SQL = SQL & " LEFT JOIN SottoCategoria ON PortalexCategoria.SubCatID = SottoCategoria.SubcatID"
			SQL = SQL & " WHERE PortalexCategoria.PortaleID="& PortaleID 
			SQL = SQL & " ORDER BY PortalexCategoria.List"
			'Response.Write(SQL)
			rs.Open SQL, Connection
			If not rs.Eof Then
				arrCategoria = rs.GetRows()
				totCategoria = UBound(arrCategoria,2)
				CategoriaCOD = arrCategoria(6,0)
			Else
				totCategoria = -1
			End If
			rs.close
		End If
		Set rs = Nothing
	End If
Else 'inserisci o correggi
	POazienda = request("POazienda")
	POfax = request("POfax")
	POdescr = request("POdescr")
	POurl = request("POurl")
	For i = 1 to 5
		POemail(i) = request("POemail"&i)
	Next
	PoIndirizzo = request("PoIndirizzo")
	POcap = request("POcap")
	POcitta = request("POcitta")
	POprov = request("POprov")
	CategoriaID = FixNumInt(request("CategoriaID"),0)
	For i = 1 to 3
		POtel(i) = request("POtel"&i)
		PObool(i) = request("PObool"&i)
		'CategoriaID(i)= request("CategoriaID"&i)
	Next
	AnagraficaID = request("AnagraficaID")
	POvisibile = request("POvisibile")
	POevid = request("POevid")
	MappaCoordID = request("IDPortaleMappaDett")
	approva = request("approva")
	POdataPub = request("POdataPub")
End If
If arrRegioniSel<>"" Then 
  arrValoriTxt = split(arrRegioniSel,",")
Else
  arrValoriTxt = ""
End If

'For i = 1 to 3
'	If CategoriaID(i)=Null Then CategoriaID(i)= ""
'Next

If CategoriaID = 0 Then
	CategoriaID = FixNumInt(Request.Cookies("nav")("CategoriaID"),0)
End If
	
If POprov = "" OR IsNull(POprov) Then
	POprov = " "
End If

If PObool(1) = "" OR IsNull(PObool(1)) Then
	PObool(1) = False
End If

conta = 1
%>
<form  method="POST" action="/easyPortal/ePAgg.asp" name="ins_Ospite">
  <div class="table-responsive_x">
    <table class="table table-sm table-bordered" id="registrazione">
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%"><label>Titolo/Nome</label></th>
        <td ><input class="form-control" type="text" name="POazienda" value="<%= POazienda %>"></td>
      </tr>
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%"><label>Descrizione</label></th>
        <td><textarea class="form-control" name="POdescr" id="POdescr" style="float: left;"><%= POdescr %></textarea></td>
      </tr>
            <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%" ><% If CnfCategorieLivMax=1 Then %>
          <%= etiSettore %>
          <% Else %>
          <%= etiCategoria %>
          <% End If %>
        </th>
        <td ><% 
		If cnfPortalCategorieMulti=False Then
			SelectCategoriaAll "CategoriaCod", ModuloID, True
		Else
			CheckboxCategoriaAll CategoriaCOD, strCategoriaCOD, ModuloID
		End If 
		%></td>
      </tr>
      <% If azione="modifica" AND CnfStoreCategorieMulti = True Then %>
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%" >Questo cliente &egrave; attualmente presente in:</th>
        <td><ol>
            <%
				For i=0 TO TotCategoria 	
				CategoriaCanc = arrCategoria(0,i) 'ID - Attenzione!! Usare ID e non CategoriaID o SubcatID!!
				Response.Write("<li><a title=""Rimuovi dalla Categoria"" href=""/easyPortal/PortalCatMultiCanc.asp?cid="&CategoriaCanc &"&PortaleID="&PortaleID &"&ParamBack="& Server.UrlEncode(ParamBack) &""">")
				Response.Write(UCASE(arrCategoria(3,i)))
				Response.Write(" - " & arrCategoria(2,i))
				If arrCategoria(5,i)<>"" Then Response.Write(" - " & arrCategoria(5,i))
				Response.Write("&nbsp;&nbsp;&nbsp;<button title=""Rimuovi dalla categoria""  data-toggle=""tooltip"" class=""btn btn-danger btn-xs""><i class=""fa fa-trash fa-lg""></i></button>&nbsp;&nbsp;")
				Response.Write("</a></li>")
			Next
				%>
          </ol>
          <span class="info">Per rimuovere il cliente da una categoria clicca sulla riga del'elenco corrispondente.</span></td>
      </tr>
      <% End If %>
      
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1 %></th>
        <th width="25%"><label>Regioni dove mostrarlo</label></th>
        <td class="row"><%  
        For i_txt=0 to ubound(eval("arrRegioni"),2) 
          val = eval("arrRegioni")(0,i_txt)
          %>
          <div class="col-auto">
            <input name="arrRegioni" type="checkbox" id="arrRegioni_<%= val %>" value="<%= val %>"  <%= SimpleArrayChecked( val , arrValoriTxt) %>/>
            <%= eval("arrRegioni")(1,i_txt) %></div>
             <% 
          Next 
          %>
          <div class="col-auto">
            <input name="arrRegioni" type="checkbox" id="arrRegioni_99" value="99"  <%= SimpleArrayChecked(99, arrValoriTxt) %>/><span class="text-danger">
            tutte le Regioni</span></div>
        </td>
      </tr>
      <% If ePIndirizzo=True Then %>
      <tr >
        <th colspan="3"><h4>Recapiti</h4></th>
      </tr>
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1 %></th>
        <th width="25%"><label>Sito Web</label></th>
        <td><input class="form-control" name="POurl" type="text" placeholder="https://" value="<%= POurl %>"></td>
      </tr>
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%"><label><%= LIndirizzo %></label></th>
        <td ><input class="form-control" type="text" name="PoIndirizzo" value="<%= PoIndirizzo %>">
        </td>
      </tr>
      <% End If ' ePIndirizzo%>
      <% If ePCitta=True Then %>
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%"  ><label><%= LCitta %></label></th>
        <td class="row">
          <div class="col-auto">
            <input class="form-control" type="text" name="POcitta" value="<%= POcitta %>">
          </div>
          <div class="col-auto"><%= LCap %></div>
          <div class="col-auto"><input class="form-control" type="text" name="POcap" value=<%= POcap %>></div>
          
          <div class="col-auto"><%= LProv %></div>
          <div class="col-auto"><select class="form-control" size="1" name="POprov" id="POprov">
              <option value="" <%= selected(POprov, "00") %>> <%= lscegli %> </option>
              <option value="0" <%= selected(POprov, "0") %>>Outside Italy</option>
              <% For i=0 to UBOUND(arrProv,2) %>
              <option value="<%= arrProv(0, i) %>" <%= selected(POprov, arrProv(0,i)) %>><%= arrProv(1, i) %> </option>
              <% Next %>
            </select>
          </div></td>
      </tr>
      <% End If %>
      <% If ePTelefoni=True Then %>
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%" ><label><%= LTel1 %></label></th>
        <td class="row"><div class="col">
            <input class="form-control" type="POtext" name="POtel1" value="<%= POtel(1) %>" placeholder="<%= lTel1 %>">
          </div>
          <div class="col">
            <input class="form-control" name="POtel2" type="text" id="POtel2" value="<%= POtel(2)%>"  placeholder="<%= lTel2 %>">
          </div>
          <div class="col">
            <input class="form-control" name="POtel3" type="text" id="POtel3" value="<%= POtel(3) %>"  placeholder="<%= lTel3 %>">
          </div>
          <div class="col">
            <input class="form-control" name="POfax" type="text" id="POfax" value="<%= POfax %>" placeholder="Fax">
          </div></td>
      </tr>
      <% End If ' ePTelefoni%>
<% If ePMailAggiuntive=True Then %>
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%"><label><%= lemail %></label></th>
        <td class="row"><% For i =1 to 3 %><div class="col">
          <input class="form-control" name="POemail<%= i %>" type="text" value="<%= POemail(i) %>" placeholder=" recapito <%= i %>">
          </div>
          <% Next %></td>
      </tr>
      <% End If %>
      
      <% If TipoUtente>=Redazione Then %>
        <% For i=1 to 3 %>
          <% If ePlbool(i)<>"" Then %>
          <tr>
            <th width="50" >&nbsp;</th>
            <th width="25%"><%= ePlbool(i) %></th>
            <td><input name="PObool<%= i %>" type="checkbox" id="PObool<%= i %>" value="1" <%= CHECKED(PObool(i), True)  %>></td>
          </tr>
          <% End If %>
        <% Next %>
      <% End If %>
      <tr >
        <th colspan="3"><h4>Account</h4></th>
      </tr>
      <tr>
        <th ><%= conta%>
          <% conta=conta+1%></th>
        <th >Collegato all'account (AnagraficaID)</th>
        <td class="row"><div class="col-auto"><input class="form-control" type="text" name="AnagraficaID" value="<%= AnagraficaID %>">
          &nbsp;&nbsp;<strong><%= Nick %></strong> &nbsp;&nbsp;
          <% If AnagraficaID>0 Then %>
          <a class="btn btn-default" target="_blank" href="/easyUsers/RedazUtenteMod.asp?AnagraficaID=<%= AnagraficaID %>">vedi</a>
          <% End If %></div><div class="col-auto">Se 0: inserito da Aldersoft</div></td>
      </tr>
      <tr>
        <th ><%= conta%>
          <% conta=conta+1%></th>
        <th >Tipo iscrizione</th>
        <td ><% If TipoUtente>=Redazione Then %>
          <select class="form-select" name="POTipo" id="POTipo">
            <% For i=0 to UBOUND(arrPOTipo,2) 
		  	If arrPOTipo(1,i)<>"" Then %>
            <option value="1" <%= selected(POTipo,arrPOTipo(0,i)) %>><%= arrPOTipo(1,i) %></option>
            <% 
		  	End If
		  Next %>
          </select>
          <% Else %>
          <% 
		  SELECT CASE POTipo 
		  CAse 1
		  	Response.Write("<strong>Periodo di prova (gratuito)</strong>")
		  CAse 2
		  	Response.Write("<strong>"& etiPortaleAzienda &" BASIC</strong>")
		  Case 3
		  	Response.Write("<strong>"& etiPortaleAzienda&" PLUS</strong>")
		  Case 4
		  	Response.Write("<strong>E-Commerce</strong>")
		  END SELECT
		  %>
          <% End If %></td>
      </tr>
       <tr>
        <th ><%= conta%>
          <% conta=conta+1%></th>
        <th>Online dal</th>
        <td><input class="form-control datepicker" type="text" name="POdataPub" value="<%= POdataPub %>" style="width:auto !important" /></td>
      </tr>
      
      <tr>
        <th width="50" ><%= conta%>
          <% conta=conta+1%></th>
        <th width="25%">Visibilit&agrave;</th>
        <td> Non visibile
          <input name="POvisibile" type="checkbox" id="POvisibile" value="0" <%= CHECKED(POvisibile, False)  %>>
          <% If ePPromoMax>0 Then %>
          Evidenza
          <input name="POEvid" type="checkbox" id="POEvid" value="1" <%= CHECKED(POEvid, True)  %>>
          <% End If %></td>
      </tr>
      <tr>
        <td colspan="3" class="text-center"><input type="hidden" name="PortaleID" value="<%= PortaleID %>">
          <input type="hidden" name="ParamBack" value="<%= ParamBack %>">
          <button class="btn btn-primary" type="submit"><%= BtnSubmit %></button></td>
      </tr>
    </table>
  </div>
</form>
