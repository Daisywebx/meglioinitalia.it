<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 2


Dim SchedaID, SchNome
Dim SQL, rs
Dim conf
Dim fs
Dim fileimg1, fileimg2, fileCanc
Dim ParamBack, pg

azione = "verificaDB"
conf = FixBoolean(request("confirm"))
SchedaID = FixNumInt(Request("ID"),0)
ParamBack = Request("ParamBack")
pg = FixNumInt(Request("pg"),1)

backpage = "FotoMod.asp?SchedaID="& SchedaID &  ParamBack  & "&pg=" & pg
TitoloPagina = btnCancella & " "& etiFoto & " "& etiPreview
%>
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<!doctype html><html lang="<%= strLang %>"><!-- #BeginTemplate "/Templates/gestione.dwt.asp" --><!-- DW6 -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- #BeginEditable "doctitle" --> 
<title><%= TitoloPagina %></title>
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
<% 
SQL = "SELECT SchNome"& LangAreaPred&", SchFotoM, SchFoto from CatSchede WHERE SchedaID=" & SchedaID
'response.write SQL
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenKeyset, adLockOptimistic 
If rs.EOF Then
	errore = errore + 1
Else
  SchNome = rs("SchNome"& LangAreaPred)
  fileimg1 = rs("SchFotoM")
  fileimg2 = rs("SchFoto")

End If
rs.close
Set rs = Nothing
If errore>0 Then
	errorform "Non è stata trovata la scheda indicata", backpage
Else
	If conf = True Then
		Set fs = Server.CreateObject("Scripting.FileSystemObject")
		If fileimg1<>"" Then 'cancello icone (min, square, rect)
			fileCanc = Server.MapPath(eSIcoPerc & fileimg1)
			If fs.FileExists(fileimg1) Then fs.DeleteFile fileCanc
			fileCanc = Server.MapPath(eSImgPerc & "square/" & fileimg1)
			If fs.FileExists(fileimg1) Then fs.DeleteFile fileCanc
			fileCanc = Server.MapPath(eSImgPerc & "rect/" & fileimg1)
			If fs.FileExists(fileimg1) Then fs.DeleteFile fileCanc
		End If
		If fileimg2<>"" Then		'foto + zoom
			fileCanc = Server.MapPath(eSImgPerc & fileimg2)
			If fs.FileExists(fileCanc) Then fs.DeleteFile fileCanc
			fileCanc = Server.MapPath(eSImgPerc & "zoom/" & replace(fileimg2,".","_z."))
			If fs.FileExists(fileCanc) Then fs.DeleteFile fileCanc
		End If
		Set fs = Nothing
		SQL = "UPDATE CatSchede SET SchFotoM='',SchFoto='' WHERE SchedaID=" & SchedaID
		'Response.Write(SQL)
		Connection.Execute SQL
	Else
%>
    <table cellpadding="4" cellspacing="0" width="760" align="center" bgcolor="#FFFFFF">
      <tr> 
        <td> <form action="<%= ThisPage %>" method="post" name="conferma" id="conferma">
            <p class="evidenza"><%= msgAvvisoCanc %> <strong><%= SchNome %></strong></br> <br /><%   Response.Write eSIcoPerc & fileimg1 %> 
			<img src="<%= EsisteImg(eSIcoPerc & fileimg1) %>">
              <br />
              <br />
            <%= msgOperazioneIrreversibile %><br />
              <br />
              <input name="ID" type="hidden" value="<%= SchedaID %>" />
              <input name="confirm" type="hidden" value="True" />
              <input class="btn btn-light" type="button" name="Button" value="<%= btnBack %>" onClick="goToURL('parent','<%= backpage %>');return false" />
               <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
              <input class="btn btn-danger" type="submit" name="Submit" value="<%= btnCancella %>" />
            </p>
          </form></td>
      </tr>
    </table>
    <%
	End If
End If

ConnectionChiudi()

If conf = True AND errore=0 Then
'	Response.Redirect backpage
End If
%>
    <!-- #EndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- #BeginEditable "note" -->&nbsp;<!-- #EndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
