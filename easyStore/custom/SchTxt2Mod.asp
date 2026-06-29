<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfStore.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcliv2 = "Proprietà avanzate"

CONST TblImmagine = False	'per eventuali icone - da finire
'CREATE TABLE IF NOT EXISTS `tblschtxt1` (
'  `ID` mediumint(9) NOT NULL AUTO_INCREMENT,
'  `CategoriaID` mediumint(9) NOT NULL DEFAULT '0',
'  `Nome_it` varchar(100) COLLATE utf8_unicode_ci NOT NULL,
'  `Img` varchar(100) COLLATE utf8_unicode_ci NOT NULL,
'  `List` smallint(6) NOT NULL DEFAULT '9999',
'  `DataIns` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
'  PRIMARY KEY (`ID`)
') ENGINE=InnoDB  DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci AUTO_INCREMENT=1 ;

FUNCTION FncConteggioRicorrenze(nID)
	Dim SQL, rs
	SQL = "SELECT COUNT(SchedaID) AS conta FROM CatSchede"
	SQL = SQL & " WHERE Instr("&TblCampoScheda&"_it,'"& nID&"')>0"
'	Response.Write(SQL & "///<br />")
'	Response.End
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 
	conta = rs("conta")
	rs.close
	Set rs = Nothing
	If cdbl(conta)=0 Then
		bolCancella = True
		FncConteggioRicorrenze = "-"
	Else
		bolCancella = False
		FncConteggioRicorrenze = conta
	End If
END FUNCTION

Dim CampoID, CampoNome
Dim CampoImg, CampoList
Dim TblNome, TblCampoScheda, TblEti
Dim CancID, SelectedID 
Dim arrRecord, TotRecord
Dim SQL, rs
Dim rowcount, bg
Dim i
Dim Conta
Dim bolCancella
Dim Tabsel

TabSel = 6
TblEti = LSchTxt(2)
TblCampoScheda = "SchTxt2"
TblNome = "Tbl" & TblCampoScheda
TitoloPagina= "Aggiungi / Modifica " & TblEti


bolCancella = True
CampoNome = Fixtesto(Request("nome1"))
CampoList = Request("list")
CancID = Request("CancID")
SelectedID = Request("ID")
CategoriaID = Request("CategoriaID")
azione =  Request("azione")

If azione<>"inserisci" AND azione<>"modifica" Then azione = ""
If CancID="" OR IsNull(CancID) Then 
	CancID = 0
Else
	CancID = cdbl(CancID)
	azione = "cancella"
End If
If CampoList="" OR IsNumeric(CampoList)=False Then CampoList = "9999"
'If CategoriaID="" Then CategoriaID = Request.Cookies("store")("CategoriaID")
'If CategoriaID<>"" Then Response.Cookies("store")("CategoriaID") = CategoriaID
'If CategoriaID<>"" Then CategoriaID = Left(CategoriaID,3)

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")

If errore=0 AND azione<>"" Then
  '*** Inserisci
  If azione = "inserisci" Then 
	  SQL = "INSERT INTO " & TblNome & " (nome_it, List) VALUES "
	  SQL = SQL & "('"& CampoNome & "', 9999)"
	  'Response.Write(SQL & "///<br />")
	  Connection.Execute SQL
  End If
  
  '*** Modifica
  If azione = "modifica" Then 
	  SQL = "UPDATE "& TblNome &" SET "
	  'SQL  = SQL & " CategoriaID="& CategoriaID
      SQL  = SQL & " nome_it='"& CampoNome & "'"
  '	For i = 1 to LangMax
  '	  If eval("lang"& i)= True Then
  '	  	If Composizione(i)="" Then Composizione(LangPred)
  ''		Composizione(i) = Fixtesto(Composizione(i))
  ''		SQL  = SQL & ", nome"& suffix(i)&"='"& Composizione(i) & "'"
  '	  End If
  '  	Next
  '	If NomeFile<>"" AND IsNull(NomeFile)=False  Then
  '		SQL  = SQL & ", CompImg='"& NomeFile & "'"
  '	End If
	  SQL  = SQL & ", List=" & CampoList
	  SQL = SQL & " WHERE ID=" & SelectedID
	  Connection.Execute SQL
	  'Response.Write(SQL & "///<br />")
  End If
  
  '*** Cancella
  If azione = "cancella" Then 
	  SQL = "DELETE FROM " & TblNome & " WHERE ID=" & CancID
	  Connection.Execute SQL
	  'Response.Write(SQL & "///<br />")
  End If
End If

pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- #EndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- #BeginEditable "head" -->
<!-- #EndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- #BeginEditable "contenuto" -->
      <div class="tabbox">
        <ul class="tabs">
          <!--#include virtual="/easyAdmin/dashboard/nav/TabboxAdvanced_inc.asp"-->
        </ul>
        <div class="content">
          <div class="h_title1">Inserisci <%= TblEti %></div>
          <form action="<%= ThisPage %>" method="post"  <% if TblImmagine=true then %>enctype="multipart/form-data" <% End If %> name="Nuovo" id="Nuovo">
            <table width="100%" border="0" cellspacing="1" cellpadding="4" align="center" class="table table-sfondo">
              <tr>
                <th>etiOrdinamento&nbsp; </th>
                <th><%= TblEti %></th>
                <% If TblImmagine=True Then %>
                <th>Immagine/Logo</th>
                <% End If %>
                <th>&nbsp;</th>
              </tr>
              <tr>
                <td><input type="text" name="List" size="4" /></td>
                <td><%
		  	For i = 1 to LangMax
				If eval("lang"& i)= True Then 
					 If ModLingue>1 Then %>
                  <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" border="0" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" align="texttop" />
                  <% 	 End If %>
                  <input name="Nome<%= i %>" type="text" id="Nome<%= i %>" size="40" />
                  <br />
                  <% End If 
		  Next %></td>
                <% If TblImmagine=True Then %>
                <td><input name="CampoImg" type="file" id="CampoImg" size="20" /></td>
                <% End If %>
                <td align="right"><input type="hidden" name="azione" value="inserisci" /><button class="btn btn-primary" type="submit">Inserisci</button></td>
              </tr>
            </table>
          </form>
          <br />
          <%
'*** Seleziono elementi create
SQL = "SELECT * FROM " & TblNome
'*** Attivare se suddivisi per categoria (da completare)
'SQL = SQL & " WHERE CategoriaID="& CategoriaID
SQL = SQL & " ORDER BY List, Nome" & suffix(LangPred)
rs.Open SQL, Connection, adOpenForwardOnly, adLockReadOnly 

If not rs.EOF Then
%>
          <div class="h_title2">Elenco <%= TblEti %></div>
          <table width="100%" border="0" align="center" cellpadding="4" cellspacing="1" class="table table-sfondo">
            <tr>
              <th width="20">ID</th>
              <th width="20"><%= etiOrdinamento %></th>
              <% If TblImmagine = True  Then %>
              <th width="20">Logo</th>
              <% End If %>
              <th><%= TblEti %></th>
              <% If TblImmagine=True Then %>
              <th>Immagine/Logo</th>
              <% End If %>
              <th width="30" align="center" valign="middle" nowrap="nowrap" bgcolor="#FFDE08">In uso</th>
              <th width="30" align="center" valign="middle" bgcolor="#FFDE08"><%= BtnModifica %></th>
              <th width="30" align="center" valign="middle" bgcolor="#FFDE08"><%= BtnCancella %></th>
            </tr>
            <%
Do While Not rs.EOF
	rowcount = rowcount + 1
	CategoriaID = rs("CategoriaID")
	CampoID = rs("ID")
	CampoList = rs("List")
	CampoImg = rs("Img")
	
	If CampoImg<>"" Then 
		CampoImg = "/easyUp/logo/" & CampoImg
	Else
		CampoImg = "/easyAdmin/common/images/spacer.gif"
	End If
	If CampoList="9999" Then CampoList=""
	If SelectedID=cstr(CampoID) Then
		bg = "bg3"
	Else
		If (rowcount MOD 2)<> 0 Then ' colore righe alternate
			bg = "bg1"
		Else
			bg =" bg2"
		End If
	End If 	
	
%>
            <form action="<%= ThisPage() %>" method="post" <% if TblImmagine=true then %>enctype="multipart/form-data" <% End If %> name="FrmElemento<%= CampoID %>" id="FrmElemento<%= CampoID %>">
              <tr>
                <td align="right"><%= CampoID %></td>
                <td align="center"  class="<%= bg%>"><input name="list" type="text" value="<%= CampoList %>" size="2" /></td>
                <% If TblImmagine=True Then %>
                <td  class="<%= bg%>"><img src="<%= CampoImg %>" /></td>
                <% End If %>
                <td  class="<%= bg%>"><%
	  For i = 1 to LangMax
		If eval("lang"& i)= True Then 
			If ModMultiLingua = True Then %>
                  <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" border="0" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" align="texttop" />
                  <% End If %>
                  <input name="Nome<%= i %>" type="text" id="Nome<%= i %>" value="<%= rs("Nome"&suffix(i)) %>" size="40" />
                  <% End If %>
                  <% Next %></td>
                <% If TblImmagine=True Then %>
                <td  class="<%= bg%>"><input name="CampoImg" type="file" id="CampoImg" value="<%= rs("Img") %>" size="30" /></td>
                <% End If %>
                <td width="30" align="center" class="<%= bg%>"><% If TotRecord>=0 Then %>
                  <strong><%= FncConteggioRicorrenze(CampoID) %></strong>
                  <% End If %>
                  &nbsp;</td>
                <td width="30" align="center" class="<%= bg%>"><input type="hidden" name="ID" value="<%= CampoID %>" /><input type="hidden" name="azione" value="modifica" />
                  <button class="btn btn-sm btn-warning" type="submit" title="<%= EtiAggiornaRiga %>" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise fa-lg"></i></button></td>
                <td width="30" align="center" class="<%= bg%>"><% If BolCancella = True Then %>
                  <a href="<%= ThisPage %>?CancID=<%= CampoID %>"><i class="fas fa-trash-alt fa-lg text-danger"></i></a>
                  <% Else  %>
                 <i class="fas fa-trash-alt fa-lg grigio"></i>
                  <% End If %></td>
              </tr>
            </form>
            <% 
	i = i + 1
	rs.MoveNext
Loop 
%>
          </table>
          <%
End If 'rs.EOF
rs.Close
Set rs = Nothing 
ConnectionChiudi()
%>
        </div>
        <!-- content --> 
      </div>
      <!-- tabbox --> 
      <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" --><!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
