<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
If TipoUtente<UtenteMinNews Then	'vedi aspheader.asp
	Response.Redirect "/easyAdmin/index.asp"
End If 

ModuloID = Request("ModuloID")
If ModuloID = "" OR IsNull(ModuloID) Then ModuloID = 1
bcLiv2 = etiCancella

Dim SchedaID
Dim titolo, anteprima, foto
Dim conferma, confermaImg
Dim SQL, rs
Dim fs, filetxt, fileimg
Dim FolderBak, FileBak
Dim NomeTbl, NomeCampo
Dim GestoreCanc
Dim conta
Dim i
Dim ParamBack
Dim TabSel
Dim back
Dim cnt

TabSel = 6
azione = "verifica"

PageID = FixNumInt(Request("PageID"),0)
categoriaCOD = Request("categoriaCOD")
conferma = FixBoolean(Request("conferma"))
confermaImg = FixBoolean(Request("confermaImg"))
ParamBack = ParamPagina(Request.QueryString, "PageID")
back = Request("back")

If ParamBack<>"" Then ParamBack = replace(ParamBack,"?", "") 'la funzione restituisce il ? iniziale
If ParamBack="" Then ParamBack = Request.Form("ParamBack")

'***BackPage
SELECT Case ModuloID
	Case "1", 1
	  BackPage = "PagesElenco.asp?" & ParamBack
	  If back = "pub" AND conferma<>True Then BackPage = "/easyPages/Page.asp?pageid=" & PageID
	Case Else
	  If len(categoriaCOD)=3 Then
		  Backpage = "/easyAdmin/categorie/SettoreMod.asp?ModuloID=" & ModuloID
		  NomeTbl = "Settore"
		  NomeCampo = "Settore"
	  End If
	  If len(categoriaCOD)=6 Then
		  Backpage = "/easyAdmin/categorie/CategoriaMod.asp?SettoreCOD=" & left(categoriaCOD,3)
		  NomeTbl = "Categoria"
		  NomeCampo = "Cat"
	  End If
	  If len(categoriaCOD)=9 Then
		  Backpage = "/easyAdmin/categorie/SubcatMod.asp?CategoriaCOD=" & left(categoriaCOD,6)
		  NomeTbl = "Sottocategoria"
		  NomeCampo = "Subcat"
	  End If
End SELECT

ConnectionApri()
'*** Raccolta dati
SQL = "SELECT Pages.PageID, Pages.PageCod, Pages.foto1, GestoreCanc, Titolo"&LangAreaPred&",anteprima" & LangAreaPred
SQL = SQL & " FROM Pages LEFT JOIN PagesLang ON Pages.PageID = PagesLang.PageID"
SQL = SQL & " WHERE Pages.PageID=" & PageID
'If tipoutente<100 Then
'	SQL = SQL & " AND Pages.GestoreCanc=True"
'End If
If cint(tipoutente)<50 Then
	SQL = SQL & " AND Pages.AnagraficaID=" & IDutente
End If
If cint(tipoutente)<100 Then
	SQL = SQL & " AND Pages.GestoreCanc='1'" 
End If
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If rs.EOF then
	conta = 0
	'*** pulisco la tabella settori/categorie... se necessario
	If ModuloID>1 AND categoriaCOD<>"" Then
		SQL = "UPDATE "& NomeTbl&" SET "& NomeCampo&"PageID=0 WHERE "& NomeCampo&"PageID=" & PageID
		Connection.Execute SQL
	End If
Else
	conta = 1
	PageCod = rs("PageCod")
	Titolo = rs("Titolo" & LangAreaPred)
	anteprima = rs("anteprima" & LangAreaPred)
	GestoreCanc = rs("GestoreCanc")
	Foto = rs("foto1" )

End If	
'rs.close
Set rs = Nothing

TitoloPagina = "<em>"& bcLiv2 &":</em> " & Titolo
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
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
          <%
'*** verifica dati obbligatori
If PageID = 0 Then
	errorForm "Occorre inserire il numero della pagina da cancellare", backPage
End If

If conta=0 Then
	If ModuloID>1 AND categoriaCOD<>"" Then
		SQL = "UPDATE "& NomeTbl&" SET "& NomeCampo&"PageID=0 WHERE "& NomeCampo&"PageID=" & PageID
		Connection.Execute SQL, cnt
	End If
	'Response.Write(SQL & "//" & cnt & "//")
	If cnt>0 Then
		Response.Write("<div class=""alert alert-warning""><p>La pagina selezionata risulta essere stata cancellata.</p></div>")
	Else
	  Response.Write("<div class=""alert alert-warning""><p>La pagina selezionata non &egrave; stata trovata oppure non sei autorizzato alla cancellazione della pagina scelta.</p></div>")  
	End If
	errore = errore + 1
End If

If GestoreCanc=False AND errore=0 Then
	If TipoUtente=100 Then
		Response.Write("<div class=""alert alert-warning""><p>La pagina è protetta da cancellazione.<br />Se desideri comunque rimuoverla, modifica l'opzione ""<strong>Pagina non cancellabile</strong>"" dalla pagina <a href=""/easyPages/DatiMod.asp?pageid="& PageID &  ParamBack&""">"&EtiPageDetails&"</a></p></div>")
	Else
		Response.Write("<div class=""alert alert-warning""><p>La pagina è protetta da cancellazione.<br />Se desideri comunque rimuoverla, rivolgiti al Webmaster</p></div>")
	End If
	errore = errore + 1
End If


If errore = 0 Then	
	If conferma = True Then
		Set fs = Server.CreateObject("Scripting.FileSystemObject")
		'***verifica esistenza cartelle
		FolderBak = Server.MapPath(eNPagePerc & "deleted/")
		If fs.FolderExists(FolderBak)=False Then 
			fs.CreateFolder (FolderBak)
		End If
		For i = 1 to LangMax
			If eval("lang"& i)= True Then
				filetxt = PageID & "_" & lang & ".htm"
				filebak = FolderBak & filetxt
				filetxt = Server.MapPath("\editor\"& filetxt)
				If fs.FileExists(filetxt) Then 
					fs.MoveFile filetxt, filebak
					'fs.Deletefile filetxt
				End If 
			End If
		Next
	'	'*** cancello immagini associate
	'	If confermaImg = True Then 
	'		For i=1 to 5
	'			fileimg = foto(i)
	'			If fileimg<>"" Then
	'				fileimg = Server.MapPath(eNImgPerc & fileimg)
	'				If fs.FileExists(fileimg) Then
	'					fs.DeleteFile fileimg
	'				End If
	'			End If
	'		Next
	'	End If
		'*** cancello il contatore
		filetxt = Server.MapPath("\easyUp\editor\cnt\" & PageID & "_cnt.txt")
		If fs.FileExists(filetxt) Then
			fs.DeleteFile filetxt
		End If
		Set fs = Nothing
				
		'*** Cancella Pages 
		If PageID>0 Then 
			SQL = "DELETE  FROM Pages WHERE PageID=" & PageID
			Connection.Execute SQL
			
			SQL = "DELETE  FROM PagesLang WHERE PageID=" & PageID
			Connection.Execute SQL
			
			SQL = "DELETE  FROM FotoExtra WHERE PageID=" & PageID
			Connection.Execute SQL 
			
			SQL = "DELETE FROM TblMedia WHERE PageID=" & PageID
			Connection.Execute SQL 
			
			SQL = "DELETE TblDocumentiRelaz.*, TblDocumenti.* FROM TblDocumentiRelaz LEFT JOIN TblDocumenti ON  TblDocumentiRelaz.DocumentoID = TblDocumenti.DocumentoID WHERE TblDocumentiRelaz.PageID=" & PageID
			'Connection.Execute SQL 
		End If
		If ModuloID>1 Then
			If categoriaCOD<>"" Then
				SQL = "UPDATE "& NomeTbl&" SET "& NomeCampo&"PageID=0 WHERE "& NomeCampo&"PageID=" & PageID
				Connection.Execute SQL
			End If
		Else	'ModuloID = 1 - Pages
		  SQL = "DELETE  FROM TblRelazioni WHERE PageID=" & PageID
		  Connection.Execute SQL
		End If	'Modulo
	Else	'Richiesta conferma
	%>
    <div class="container">
    	<div class="jumbotron">
			<form action="/easyPages/PageCanc.asp" method="post" name="cancella" id="cancella">
				<p class="leading"><%= msgAvvisoCanc %><br><%= msgOperazioneIrreversibile %>
					<blockquote>
						<a href="/easyPages/Page.asp?pageid=<%= PageID %>" target="_blank"><strong><%= Titolo %></strong> (PageID <%= PageID %>)</a><br /><%= anteprima %><br />&nbsp; 
					</blockquote> 
					<div class="text-center">
						<input type="hidden" name="categoriaCOD" value="<%= categoriaCOD %>" />
						<input type="hidden" name="ModuloID" value="<%= ModuloID %>" />
						<input type="hidden" name="PageID" value="<%= PageID %>" />
						<input type="hidden" name="conferma" value="True" />
						<input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
						<input type="hidden" name="back" value="<%= back %>" />
						<button type="button" class="btn btn-secondary" onClick="window.location.href='<%= BackPage %>'"><%= EtiElenco%> <%= EtiPagine %></button>
						&nbsp; &nbsp;
						<button type="submit" class="btn btn-danger"><%= BtnCancella %></button>
					</div>
				</p>
			</form>
		</div>
	</div>
          <%
	End If '*** CONFERMA
End If	'errore=0

If conferma = True AND errore = 0 Then
	ConnectionChiudi()
	'*** Aggiorna PageCod
	'If categoriaCOD=CategoriaCODNavPred Then 
	'Server.Execute "/easyPages/pagecod/CodRicrea.asp" NON USARE!!! prima di aver verificato il MenuPos
	
	Response.Redirect BackPage
End If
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
<!-- #BeginEditable "scripting" -->&nbsp;<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
