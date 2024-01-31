<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyPortal/setup/cnfPortale.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 
ModuloID = 3
TitoloPagina = etiElenco & " delle Aziende"

Dim PortaleID, PortaleIDSel
Dim AnagraficaID
Dim DataPub
Dim POazienda, POUrl, POemail, iniz  'variabili per la funzione di ricerca
Dim POvisibile, POtipo
Dim MappaID, MappaCoordID
Dim NomeDominio, POcitta
Dim PObool(3), POevid(3)
Dim POFotoTot, POAllegatiTot, POMediaTot
Dim POCreditiDisponibili 
Dim RegioneSel, LocalitaSel
Dim arrIniz, TotIniz, etiIniz
Dim arrConta, TotConta
Dim SQL, rs, strSQL, JoinSQL
Dim conta, ContaProdotti
Dim pg, pgMaxRighe, pgtot
Dim rowCount, i
Dim strLink, link, strLinkiniz
Dim bg
Dim campo
Dim selezione, cong
Dim visibilita
Dim ordina

selezione = 0
pgMaxRighe = 100

strLink = "&VediAdmin=1"		'obbligatorio per paginazione

PortaleIDSel = FixNumInt(Request("PortaleID"),0)
If PortaleIDSel=0 Then PortaleIDSel = FixNumInt(Request("ID"),0)
MappaCoordID = FixNumInt(Request("MappaCoordID"),0)
MappaID = FixNumInt(Request("MappaID"),0)
iniz = Request("iniz")
DataPub = Request("POdataPub")
CategoriaCOD = Request("CategoriaCOD")
POazienda = FixTesto(Request("POazienda"))
POCitta = FixTesto(Request("POcitta"))
POUrl = FixTesto(Request("POUrl"))
POemail = Trim(Request("POemail"))
POtipo = Request("POtipo")
visibilita = lcase(Request("visibilita"))
ordina = Request("o")
pg = FixNumInt( Request( "pg" ),1 )
bolcerca = FixNumInt( Request( "bolcerca" ),0 )

For i=1 to 3
	PObool(i) = Request("PObool"&i)
	POevid(i) = Request("POevid"&i)
Next
If ordina="" Then ordina = " Portale.POAzienda ASC"
strLink = strLink & "&o=" & ordina	

'*** FILTRO
If PortaleIDSel>0 AND bolcerca="1" Then
	strSQL = strSQL  & " WHERE Portale.PortaleID="& PortaleIDSel
	TitoloPagina = TitoloPagina & " - Cerca per ID: "& PortaleIDSel
	selezione = 1
Else
  cong = " WHERE "
  If CategoriaCOD<>"" AND CategoriaCOD<>"0" Then
	  strSQL = strSQL  & cong & " Categoria.CategoriaCOD = '" & CategoriaCOD & "'"
	  selezione = 1
	  cong = " AND "
	  strLink = strLink & "&CategoriaCOD=" &CategoriaCOD
  End If
	  
  If POazienda<>"" Then
	  strSQL = strSQL  & cong & "(POazienda LIKE '%"& POazienda &"%')"
	  TitoloPagina = "Cerca per Azienda: "& POazienda
	  selezione = 1
	  cong = " AND "
	  strLink = strLink & "&POazienda=" &POazienda
  End If
  
  If POcitta<>"" Then
	  strSQL = strSQL  & cong & "(POcitta LIKE '%"& POcitta &"%')"
	  TitoloPagina = "Cerca per Città: "& POcitta
	  selezione = 1
	  cong = " AND "
	  strLink = strLink & "&POcitta=" &POcitta
  End If
  
  If POurl<>"" Then
	  strSQL = strSQL  & cong & "(POurl LIKE '%"& POurl &"%')"
	  TitoloPagina="Cerca per dominio: "& POurl
	  selezione = 1
	  cong = " AND "
	  strLink = strLink & "&POazienda=" &POazienda
  End If
  
  If POemail<>"" Then
	  strSQL = strSQL  & cong & "(POemail1 LIKE '%"& POemail &"%')"
	  TitoloPagina="Cerca per Email: "& POemail
	  selezione = 1
	  cong = " AND "
	  strLink = strLink & "&POemail=" &POemail
  End If
End If

	
'If DataPub>0 Then '************ATTENZIONE RISCRIVERE!!
'		If DataPub=365 Then
'		'DatePart('yyyy',POdataPub)>" & dataAnno & " OR (DatePart('yyyy',POdataPub)=" & dataAnno & " AND DatePart('m',POdataPub)>=" & dataMese & ")
'			strSQL = strSQL & cong & " POdataPub<#CurDate()-DataPub#"
'		Else
'			strSQL = strSQL & cong & " POdataPub>#CurDate()-DataPub#"
'		End If
'		 TitoloPagina="Cerca per Data Modifica: "& DataPub
'		 selezione = 1
'		 cong = " AND "
'		 strLink = strLink & "&POdataPub=" &DataPub
'End If
	
If MappaCoordID>0 Then
	 strSQL = strSQL & cong & " TblRelazioni.MappaCoordID=" & MappaCoordID
	 TitoloPagina="Cerca per zona: "& MappaCoordID
	 selezione = 1
	 cong = " AND "
	 strLink = strLink & "&MappaCoordID=" &MappaCoordID
End If 
	

If visibilita<>"" Then
  SELECT CASE visibilita
    CASE "ecommerce"
    strSQL = strSQL & cong & " POeCommerce='1'"
	  TitoloPagina = TitoloPagina &  " - ECommerce"

    CASE "non visibile"
    strSQL = strSQL & cong & " POvisibile='0'"
    TitoloPagina = TitoloPagina & " - NON VISIBILI" 

    CASE "evid1", "evid2", "evid3"
    strSQL = strSQL & cong & " PO"& visibilita &"='1'"
    TitoloPagina = TitoloPagina & " -" & eval("L"& visibilita)

    CASE "bool1", "bool2", "bool3"
    strSQL = strSQL & cong & " PO"& visibilita &"='1'"
    TitoloPagina = TitoloPagina & " -" & eval("ePlbool("& right(visibilita,1) &")")

    CASE Else
    strSQL = strSQL & cong & " PO"& visibilita &"='1'"
    TitoloPagina = TitoloPagina & " - VISIBILI" 
  END SELECT
  selezione = 1
  cong = " AND "
	strLink = strLink & "visibilita=" &  visibilita
End If	

If iniz<>"" Then
	' strSQL = strSQL & cong & " (left(POazienda, 1)='" & iniz & "' OR MID(POurl,5,1)='" & iniz & "')"	
	'strSQL = strSQL & cong & " (MID(POurl,5,1)='" & iniz & "')"
	strSQL = strSQL & cong & " (left(POAzienda,1)='" & iniz & "')"
	TitoloPagina="Cerca per iniziale: "& iniz
	selezione = 1
	cong = " AND "
	strLinkiniz = strLink
	strLink = strLink & "&iniz=" & iniz
End If

'*** JoinSQL  
'JoinSQL = " FROM (( (Portale LEFT JOIN PortalexTipoSito ON Portale.PortaleID = PortalexTipoSito.PortaleID)"
'
'JoinSQL = JoinSQL & " LEFT JOIN PortalexCategoria ON Portale.PortaleID = PortalexCategoria.PortaleID)"
'JoinSQL = JoinSQL & " LEFT JOIN TblRelazioni ON Portale.PortaleID = TblRelazioni.PortaleID)"
'JoinSQL = JoinSQL & " LEFT JOIN Categoria ON PortalexCategoria.CategoriaID = Categoria.CategoriaID"

JoinSQL = "Portale LEFT JOIN PortalexTipoSito ON Portale.PortaleID = PortalexTipoSito.PortaleID"
JoinSQL = "(" & JoinSQL & ") LEFT JOIN TblRelazioni ON Portale.PortaleID = TblRelazioni.PortaleID"
JoinSQL = "(" & JoinSQL & ") LEFT JOIN PortalexCategoria ON Portale.PortaleID = PortalexCategoria.PortaleID"
JoinSQL = "(" & JoinSQL& ") LEFT JOIN Categoria ON PortalexCategoria.CategoriaID = Categoria.CategoriaID"
JoinSQL = " FROM Settore RIGHT JOIN (" & JoinSQL & ") ON Settore.SettoreID = Categoria.SettoreID"

ConnectionApri() ' deve stare Dopo il ModuloID=3
Set rs = Server.CreateObject("ADODB.Recordset")
'*** Conta
SQL = "SELECT COUNT(Portale.PortaleID) as conta "
SQL = SQL & JoinSQL & strSQL
'Response.Write(SQL)
'Response.End
rs.Open SQL, connection	''Connection
If rs.EOF Then
	conta = 0
Else
	conta = cdbl(rs("conta"))
End If
rs.close

'If pg = "" THEN pg = 1
'
'pgTot = conta \ pgMaxRighe
'If conta MOD pgMaxRighe>0 Then pgTot = pgTot + 1

'*** ArrIniziali
SQL = "SELECT Distinct(MID(PoURL,5,1)) as INIZ"
SQL = SQL & JoinSQL 
If iniz="" OR IsNull(iniz) Then
	SQL = SQL & strSQL
End If
SQL = SQL & " ORDER BY (MID(PoURL,5,1))"
'	Response.Write (SQL) &"<br />"
'	Response.End
rs.Open SQL, Connection
If Not rs.Eof Then
	arrIniz = rs.GetRows()
	TotIniz = cint(Ubound(arrIniz,2))
Else
	TotIniz = -1
End If
rs.close

'**** STORE X PORTALE
If CnfPortalStoreMax>0 Then 
  '***Conta prodotti x portale
  SQL = "SELECT count(`SchedaID`), PortaleID FROM `catschede` WHERE PortaleID>0 GROUP BY PortaleID"
  rs.Open SQL, Connection
  If Not rs.Eof Then
    arrConta = rs.GetRows()
    TotConta = cint(Ubound(arrConta,2))
  Else
    TotConta = -1
  End If
  rs.close
End If
'*** Raccoglie dati
SQL = "SELECT Portale.PortaleID, Portale.AnagraficaID, TblRelazioni.MappaCoordID, PoURL, PoAzienda, PoTipo, PoCitta, PoProv,  PODataIns, POdataPub, POdataAgg, POvisibile, POevid1, POevid2, POevid3, POPeriodoProvaInizio, POPeriodoProva, POCreditiDisponibili, PortalexCategoria.CategoriaID, PortalexCategoria.SubcatID, CAtegoria.CategoriaCOD, Categoria.CatNome" & LangArea & ", Settore.SettoreNome" & LangArea & ", POFotoTot, POAllegatiTot, POMediaTot"
SQL = SQL & JoinSQL & strSQL
SQL = SQL & " ORDER BY " & ordina & ", POurl"
SQL = SQL & " LIMIT " & (pgMaxRighe*(pg-1))& ", " & pgMaxRighe
'Response.Write(SQL & "<br>")
'Response.End
rs.Open SQL, connection, adOpenStatic, adLockReadOnly
If Not rs.EOF Then '*** Titolopagina con settore selezionato
	SettoreNome = rs("SettoreNome" & LangArea)
	CategoriaNome = rs("CatNome" & LangArea)
	NomeCategoriaFull = SettoreNome & " " & CategoriaNome
	If request("CategoriaCOD")<>"" Then TitoloPagina = TitoloPagina & " " & NomeCategoriaFull 
End If

pageMetaTitle = CDSN & " "& etiPDC&": " & TitoloPagina
%>
<!-- TEMPLATE-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplStart.asp"-->
<!-- RICERCA-->  
<!--#include virtual="/easyPortal/inc/PortalCerca_inc.asp"-->
<!-- INIZIALI--> 
<div class="text-center mb-3">
  <div class="btn-group btn-group-sm" role="toolbar">
    <% 
    If conta>0 AND TotIniz>-1 Then
      For i = 0 to TotIniz
        etiIniz = arrIniz(0,i) 
      If etiIniz="" Then etiIniz="&nbsp;"
      If etiIniz=iniz then 
        BoxStile = "btn-success"
      Else
        BoxStile = "btn-outline-primary"
      End If
      %>
            <button type="button" class="btn <%= BoxStile %>" onClick="goToURL('parent','<%= ThisPage() %>?iniz=<%= arrIniz(0,i) %><%= strLinkiniz %>');return false"><%= UCASE(etiIniz) %></button>
            <%
        Next
        If iniz<>"" Then
          Response.Write("<button type=""button"" class=""btn btn-warning"" onClick=""goToURL('parent','"& ThisPage()&"?iniz="& strLink &">');return false"">Tutti</button>")
      End If 
    End If
    %>
  </div><!--btn-group-->
</div>
<% 
If conta > 0 Then  %>
  <div class="margin-bottom-20">
    <%
    If conta = 0 Then 
      Response.Write("<strong>" & MsgNoRecords& "</strong>")
    Else
      Response.Write(MsgNRecords & "<strong>" & conta & "</strong>")
    End If
    %>
  </div>
  <!-- PAGINAZIONE--> 
  <div class="text-center margin-bottom-20">
    <% CreaPaginazione pg, conta, pgMaxRighe, 6, strLink  %>
  </div>
  <!-- RISULTATI--> 
  <form method="post" name="FrmSelezionaSchede" id="FrmSelezionaSchede">
    <input name="ParamPage" type="hidden" value="pg=<%= pg %><%= strLink %>" />
    <table class="table table-bordered table-hover table-sm">
    <thead class="table-light">
      <tr>
        <td class="table-danger text-center" width="40"><a class="badge-cont" href="#" data-toggle="tooltip" title="ATTENZIONE Cancellazione multipla !!!" onClick="javascript:CancellazMultipla();"><i class="bi bi-lg bi-trash text-danger"></i></a></td>
        <td class="table-warning text-center" width="40"><a class="badge-cont" title="<%= etiModifica %>&nbsp;<%= etiCategoria %>" data-toggle="tooltip" data-placement="top" onClick="javascript:CambiaCategoria();"><i class="bi bi-lg bi-diagram-3"></i></a></td>
        <th class="text-center"><%= FncIcoOrdina("Portale.PortaleID","ID", "n") %></th>
        <th class="text-left"><%= FncIcoOrdina("POAzienda",lNome,  "t") %></th>
        <th class="text-left"><%= FncIcoOrdina("POURL","URL", "t") %></th>
        <th ><%= FncIcoOrdina("CatNome_it","Settore", "t") %></th>
        <th class="visible-xl"><%= FncIcoOrdina("POdataIns","Iscritto il", "d") %></th>
        <th class="visible-xl" ><%= FncIcoOrdina("POdataAgg","Aggiornato il", "d") %></th>
        <th ><%= FncIcoOrdina("POPeriodoProvaInizio","Prova dal", "d") %></th>
        <th ><%= FncIcoOrdina("POdataPub","Online dal", "d") %></th>
        <th class="text-center">Prodotti</th>
        <th class="text-center">Crediti</th>
        <th colspan="5" class="text-center"  ><%= etiAzioni %></th>  
      </tr>
      </thead>
      <tbody>
      <%
  'Visualizza elenco
  WHILE NOT rs.EOF 
    rowCount = rowCount + 1
    PortaleID = rs("PortaleID")
    AnagraficaID = rs("AnagraficaID")
    CategoriaCOD= rs("CategoriaCOD")
    CategoriaNome= rs("CatNome" & LangArea)
    MappaCoordID = FixNumInt(rs("MappaCoordID"),0)
    NomeDominio = rs("POurl")		'replace(,"www.","") 
    POurl = rs("POurl")

    POCreditiDisponibili = rs("POCreditiDisponibili")
    POFotoTot = FixNumInt(rs("POFotoTot"),0)
	  POAllegatiTot = FixNumInt(rs("POAllegatiTot"),0)
	  POMediaTot = FixNumInt(rs("POMediaTot"),0)

    ContaProdotti = 0
    If CnfPortalStoreMax>0 Then 
      For i = 0 to TotConta
        If arrConta(1,i) = PortaleID Then
        ContaProdotti = arrConta(0,i)
        Exit For
        End If
      Next
    End If
    bg = ""
    If rs("POvisibile")="0" Then 	bg = " class=""table-secondary"""
    If PortaleID = PortaleIDSel Then 	bg = " class=""table-success"""
  %>
          <tr <%= bg %>>
            <td  class="table-danger text-center"><% If Cint(TipoUtente)>=90 OR clng(IDutente) = rs("AnagraficaID") Then %>
              <input type="checkbox" name="CBCancellaz" value="<%=PortaleID %>" title="Cancella Scheda" />
              <% Else %>
              &nbsp;
              <% End If %></td>
            <td class="table-warning text-center"><input type="checkbox" name="CBCategoria" value="<%=PortaleID %>" title="Modifica Categoria Scheda" /></td>
            <td width="60" class="text-right"><%= PortaleID %></td>
            <td ><a href="/easyPortal/Scheda.asp?PortaleID=<%= PortaleID %>" target="_blank"><%= rs("POAzienda") %></a><br>
              <%= rs("PoCitta") %></td>
            <td ><a class="badge-cont" href="https://<%= POURL %>" rel="noopener" target="_blank"><%= NomeDominio%></a></td>
            <td><%' If azione="cerca" Then %>
              <%= CategoriaNome %>
              <%' End If %></td>
            <td class="visible-xl"><%= FormatDateTime(rs("POdataIns"),2) %></td>
            <td class="visible-xl"><% If rs("POdataAgg")<>"" Then %>
              <%= FormatDateTime(rs("POdataAgg"),2) %>
              <% End If %></td>
            <td><% If rs("POPeriodoProvaInizio")<>"" Then %>
              <%= FormatDateTime(rs("POPeriodoProvaInizio"),2) %>
              <% End If %></td>
            <td><% If rs("POdataPub")<>"" Then %>
              <%= FormatDateTime(rs("POdataPub"),2) %>
              <% End If %></td>
            <td class="text-right"><%= ContaProdotti %></td>
            <td class="text-right"><%= POCreditiDisponibili %></td>
            <td width="40" class="text-center"><a class="badge-cont" href="/easyPortal/ePMod_Admin.asp?ID=<%=PortaleID%>&pg=<%= pg %><%= strlink %>" title="<%= etiModifica %> dati <%= etiPortaleAzienda %>" data-toggle="tooltip"><i class="bi bi-lg bi-pen link-dark"></i></a></td>
            <td width="40" class="text-center"><% If AnagraficaID=0 Then %><a class="badge-cont" href="#">
              <i title="Sito inserito dalla Redazione" class="bi bi-lg bi-person-circle text-muted"></i></a>
              <% Else %>
              <a class="badge-cont" href="/easyUsers/RedazUtenteMod.asp?ModuloID=3&AnagraficaID=<%= AnagraficaID %>&back=portal&pg=<%= pg %><%= strlink %>" title="<%= etiModifica %> dati Anagrafici" data-toggle="tooltip"><i class="bi bi-lg bi-person-circle link-dark"></i></a>
              <% End If %></td>
            <% If Portalemappa = True Then %>
            <td width="40" class="text-center"><% If MappaCoordID=0 Then %>
              <a class="badge-cont" href="/easyMap/MappaCoordMod.asp?CoordID=<%=MappaCoordID %>&amp;PortaleID=<%=PortaleID %>&amp;pg=<%= pg %>&amp;v=1<%= strLink %>" title="<%= BtnAdd  %>&nbsp;<%= etiCoordinate %>" data-toggle="tooltip"> <i class="bi bi-lg bi-pin-map-fill text-danger"></i></a>
              <% Else %>
              <a class="badge-cont" href="/easyMap/MappaCoordVerify.asp?CoordID=<%=MappaCoordID%>&amp;PortaleID=<%=PortaleID %>&amp;pg=<%= pg %>&amp;v=1<%= strLink %>" title="<%= etiModifica %>&nbsp;<%= etiCoordinate %>" data-toggle="tooltip"><i class="bi bi-lg bi-pin-map-fill link-dark"></i></a>
              <% End If %></td>
            <% End If %>
            <td width="40" class="text-center">
              <a class="badge-cont" href="/easyPortal/ePImmaginiMod.asp?PortaleID=<%= PortaleID %>" title="<%= etiImmagine %>&nbsp; <%= etiPortaleAzienda %>" data-toggle="tooltip">
               <% If POFotoTot>0 Then %>
                  <span class="badge position-absolute top-0 start-50 "><%= POFotoTot %></span> 
                  <i class="bi bi-lg bi-camera"></i>
                  <% Else %>
                  <i class="bi bi-lg bi-camera text-secondary"></i>
                  <% End If %></a>
            </td>
            <td width="40" class="text-center"><% If rs("POvisibile")="1" Then %>
              <a class="badge-cont" href="/easyPortal/ePVisibilita.asp?campo=visibile&valore=False&ID=<%= PortaleID %>&pg=<%= pg %><%= strlink %>" title="<%= etiNascondi %>" data-toggle="tooltip"><i class="bi bi-lg bi-eye link-dark"></i></a>
              <% Else  %>
              <a class="badge-cont" href="/easyPortal/ePVisibilita.asp?campo=visibile&valore=True&ID=<%= PortaleID %>&pg=<%= pg %><%= strlink %>" title="<%= etiMostra %>" data-toggle="tooltip"><i class="bi bi-lg bi-eye-slash text-secondary"></i></a>
              <% End If %></td>
            <td width="40" class="text-center"><% If rs("POevid1")="1" Then %>
              <a class="badge-cont" href="/easyPortal/ePVisibilita.asp?campo=Evid1&valore=False&ID=<%= PortaleID %>&pg=<%= pg %><%= strlink %>" title="<%= LEvid1 %>" data-toggle="tooltip"><i title="<%= LEvid1 %>" data-bs-toggle="tooltip" class="bi bi-lg bi-toggle-on text-danger" aria-hidden="true"></i></a>
              <% Else  %>
              <a class="badge-cont" href="/easyPortal/ePVisibilita.asp?campo=Evid1&valore=True&ID=<%= PortaleID %>&pg=<%= pg %><%= strlink %>" title="NO <%= LEvid1 %>" data-toggle="tooltip"><i title="NO <%= LEvid1 %>" data-bs-toggle="tooltip" class="bi bi-lg bi-toggle-off text-danger" aria-hidden="true"></i></a>
              <% End If %></td>
            <!-- <td width="30" align="center"><% If rs("POevid2")="1" Then %>
              <a class="badge-cont" href="/easyPortal/ePVisibilita.asp?campo=LastProd&valore=False&ID=<%= PortaleID %>&pg=<%= pg %><%= strlink %>" title="Ultime produzioni" data-toggle="tooltip"><img src="/easyAdmin/images/LastProduction.png" alt="Ultime produzioni" title="Ultime produzioni" width="26" height="26" /></a>
              <% Else  %>
              <a class="badge-cont" href="/easyPortal/ePVisibilita.asp?campo=LastProd&valore=True&ID=<%= PortaleID %>&pg=<%= pg %><%= strlink %>" title="No Ultime produzioni" data-toggle="tooltip"> <img src="/easyAdmin/images/LastProduction_off.png" alt="No Ultime produzioni" title="No Ultime produzioni" width="26" height="26" /></a>
              <% End If %></td>--> 
            
            <!--<td width="30" class="bg-warning" align="center"><% If rs("POPeriodoProva")="1" Then %>
              <a class="badge-cont" href="/easyPortal/ePVisibilita.asp?campo=PeriodoProva&valore=False&ID=<%= PortaleID %>&pg=<%= pg %><%= strlink %>" title="Periodo di Prova" data-toggle="tooltip"><i class="fa fa-lg fa-clock-o link-dark" aria-hidden="true"></i></a>
              <% Else  %>
              <a class="badge-cont" href="/easyPortal/ePVisibilita.asp?campo=PeriodoProva&valore=True&ID=<%= PortaleID %>&pg=<%= pg %><%= strlink %>" title="Periodo di Prova (non in corso)" data-toggle="tooltip"><i class="fa fa-lg fa-clock-o grigio" aria-hidden="true"></i></a>
            <% End If %></td>--> 
          </tr>
          <%
	rs.MoveNext
WEND
%>
      </tbody>
        </table>
      </form>
      <%
End If
rs.Close
Set rs = Nothing
ConnectionChiudi()
%>
<!-- TEMPLATE-->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-1.asp"-->
<script>
function CambiaCategoria() {
   var form = document.FrmSelezionaSchede;
   var success = true;
   form.action ="/easyPortal/MultiPortaleCategoria.asp";
   form.submit();
}
function CancellazMultipla() {
   var form = document.FrmSelezionaSchede;
   form.action ="/easyPortal/MultiPortaleCanc.asp";
   form.submit();
}
</script>
<!--#include virtual="/easyAdmin/dashboard/inc/AdmTplEnd-2.asp"-->
