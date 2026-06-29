<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<%
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
'on error resume next

ModuloID = 100
bcLiv2 = etiKeywords

FUNCTION CleanCriterio( str )
	If str<>"" AND Not IsNull(str)Then
	  Dim oRegex
	  str = replace(str,"'","’") 
	  CleanCriterio = RemoveHtmlTag(str)
	  '*** remove & \ / | : , ? *  " < > control characters
	  Set oRegex = New RegExp
	  oRegex.Global = True
	  oRegex.Pattern = "\.(?![^.]*$)|,|”"
	  CleanCriterio = oRegex.Replace( CleanCriterio, "" )
	  
	  'oRegex.Pattern = "(\(|\)|\!|\+|@|\\|\/|\||,|\.|:|\?|\*|""|\<|\>|´|[\u0000-\u001F]|\u007F)"
	  oRegex.Pattern = "(\(|\)|\+|@|\\|;|:|\!|\?|\*|""|“|´|°|\<|\>|´|[\u0000-\u001F]|\u007F)"
	  CleanCriterio = oRegex.Replace(CleanCriterio, "" )
	  Set oRegex = Nothing
	End If
END FUNCTION


Dim PresetID, CriterioID
Dim CriterioIDsel, CriterioNome, CriterioPeso, CriterioLang, PresetNome
Dim SQL, rs
Dim cong, SelectSQL, JoinSQL, HavingSQL, OrdinaSQL
Dim conta
Dim strLink
Dim i, rowCount, bg
Dim arrTmp, ParamBack
Dim MsgCase, MsgTipo, MsgTesto
Dim cnt, totVariaz

cong = " WHERE " 
SelectSQL = ""
HavingSQL = ""
strLink = "&VediAdmin=1"
rowCount = 1
totVariaz = 0

PresetID = FixNumInt(request("PresetID"),0)
CriterioIDsel = FixNumInt(request("CriterioID"),0)
CriterioNome = request("CriterioNome")
'CriterioLang = FixNumInt(request("CriterioLang"), LangPred)
CriterioPeso = FixNumInt(request("CriterioPeso"),1)
azione = request("azione")
ParamBack = ParamPagina(Request.QueryString, "CriterioID")
ParamBack = ParamPagina(ParamBack, "VediAdmin")
ParamBack = ParamPagina(ParamBack, "save")

If PresetID=0 Then PresetID = FixNumInt(request.Cookies("Adm-SEOPreset"),0) 
If CriterioIDsel = 0 AND CriterioNome<>"" Then azione = "inserisci"

ConnectionApri()

CreaSEOPresetArr(0)
For i =0 to totPreset
  'Response.Write(arrPreset(0,i) & "//" & PresetID & "<br>")
  If arrPreset(0,i) = PresetID Then
	  CriterioLang = FixNumInt(arrPreset(3,i),LangPred)
	  Exit For
  End If
Next
CriterioLang = FixNumInt(CriterioLang, LangPred)
'*** Verifica dati
If azione = "inserisci" Then
	If PresetID = 0 Then 
		MsgErrore = "Occorre selezionare il preset: nessun criterio è stato salvato"
		errore = errore + 1
	Else
	  CriterioNome = Replace(CriterioNome, vbcrlf, "|")
	  CriterioNome = CleanCriterio(CriterioNome)
	  CriterioNome = Replace(CriterioNome, "||", "|")
	  arrTmp = split(CriterioNome,"|")
	  For i=0 to UBOUND(arrTmp)
		  If len(arrTmp(i))>2 Then
			  If ContaDuplicati(arrTmp(i),PresetID)=0 Then
				  SQL = "INSERT INTO seo_criteri (CriterioNome, PresetID, CriterioPeso, CriterioLang) VALUES ('"& arrTmp(i)&"', "&PresetID&", "& CriterioPeso&", "& CriterioLang&")"
				  Connection.Execute SQL, cnt
				  totVariaz = totVariaz + cnt
			  End If
		  End If
	  Next
	End If
	'If errore = 0 Then response.Redirect ThisPage() "?back=1" & Paramback
	MsgCase = "Inserisci"
	CriterioNome = ""
End If

If azione = "modifica" AND CriterioIDsel>0 Then
	If ContaDuplicati(CriterioNome,PresetID)<=1 Then	'Attenzione: è una modifica
		SQL = "UPDATE IGNORE seo_criteri SET CriterioNome='"& CriterioNome &"', PresetID="&PresetID&", CriterioPeso="& CriterioPeso&", CriterioLang="& CriterioLang&" WHERE CriterioID=" & CriterioIDsel
		Connection.Execute SQL
'SELECT @@session.warning_count;
'SELECT @@session.error_count;

		'If errore = 0 Then response.Redirect "/easyTop/CriteriElenco.asp?CriterioIDsel="& CriterioIDsel & Paramback
		MsgCase = "PaginaSalvata"
		Response.redirect "/easyTop/CriteriElenco.asp?PresetID=" & PresetID
	Else
		MsgErrore = "Il criterio inserito è gia presente nel preset indicato" 
		errore = errore + 1
	End If
End If

'*** FILTRO
If CriterioIDsel>0 Then	'attivo solo per la ricerca (altrimenti escludo tutti gli altri risultatiI
	SelectSQL = " WHERE CriterioID=" & CriterioIDsel
	TitoloPagina = etiModifica & " " & etiKeywords
	azione = "modifica"
Else
	TitoloPagina = etiPresetAggiungi
	azione = "inserisci"
End If

If CriterioIDsel>0 Then
  Set rs = Server.CreateObject("ADODB.Recordset")
  JoinSQL = " FROM SEO_criteri LEFT JOIN SEO_Preset ON SEO_criteri.PresetID=SEO_Preset.PresetID"
  
'  SQL = "SELECT COUNT(CriterioID) as conta"
'  SQL = SQL & JoinSQL & SelectSQL 
'  'Response.Write(SQL)
'  'Response.End
'  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
'  conta  = clng(rs("conta"))
'  rs.close

  SQL = "SELECT SEO_criteri.`CriterioID`, `CriterioNome`, `CriterioPeso`, `CriterioLang`, SEO_criteri.`PresetID`, SEO_criteri.`AnagraficaID`, SEO_Preset.PresetNome" 
  SQL = SQL & JoinSQL & SelectSQL 
  'Response.Write(SQL)
  'Response.End
  rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
  If rs.EOF Then
  	MsgErrore = "Il criterio indicato non è stato trovato"
	errore = errore + 1
  Else 
	  PresetID = rs("PresetID")
	  PresetNome = rs("PresetNome")
	  CriterioNome = rs("CriterioNome")
	  CriterioPeso = rs("CriterioPeso")
	  CriterioLang = rs("CriterioLang")
	  TitoloPagina = TitoloPagina & ": " & PresetNome
  End If
  rs.close
  Set rs = Nothing
End If


'*** Messaggi all'utente
SELECT CASE MsgCase
	CASE "PaginaSalvata"	
	MsgTipo = "alert alert-info"
	MsgTesto = "<strong>OK!</strong> La Scheda è stata salvata."
	
	CASE "Inserisci"	
	MsgTipo = "alert alert-info"
	MsgTesto = "<strong>OK!</strong> I criteri sono stati inseriti <strong>("& totVariaz &")</strong>. Puoi procedere con un nuovo inserimento"
	
	CASE "PaginaNonTrovata"	
	MsgTipo = "alert alert-warning"
	MsgTesto = "<strong>ATTENZIONE</strong> Scheda non trovata."
	
	CASE "RaggiuntoLimite"	
	MsgTipo = "alert alert-warning"
	MsgTesto = "<strong>ATTENZIONE</strong> E' stato raggiunto il limite delle schede che è possibile inserire."
	
	CASE "Ricorda" 'Else	'Messaggio generico
	MsgTipo = "alert alert-warning"
	MsgTesto = "<strong>Attenzione!</strong> Non abbandonare la scheda prima di aver salvato i dati."
END SELECT


ConnectionChiudi()

pageMetaTitle = CDSN & " "& etiPDC&": " & TitoloPagina
%>
<!doctype html>
<html lang="<%= strLang %>"><!-- InstanceBegin template="/Templates/gestione.dwt.asp" codeOutsideHTMLIsLocked="false" -->
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
<!-- InstanceBeginEditable name="doctitle" -->
<title><%= pageMetaTitle %></title>
<!-- InstanceEndEditable -->
<!--#include virtual="/easyAdmin/dashboard/inc/AdmStile_inc.asp"-->
<!-- InstanceBeginEditable name="head" -->
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tab-content">
      <div class="table-responsive">
        <% If MsgErrore<>"" Then %>
        <div class="alert alert-danger">
          <p><%= MsgErrore %></p>
        </div>
        <% End If 'MsgErrore %>
        <% CreaAvviso MsgTipo, MsgTesto  %>

        <form action="<%= ThisPage() %>"  style="max-width: 900px;" method="post" name="FrmDati" onClick="javascript:document.getElementById('avviso').className='alert alert-warning';document.getElementById('avvisotxt').innerHTML='<strong>Attenzione!</strong> Non abbandonare la pagina prima di aver salvato i dati.'">
          <div class="no-table-mobile"><table class="table table-bordered ">
            <tr>
              <th width="30" class="text-right hidden-xs"><%= rowCount %>&nbsp;
                <% rowCount=rowCount+1 %></th>
              <th>Archivio SEO</th>
              <td><select <%= strSelect_onChange %> name="PresetID" class="form-control">
                  <option value="0" <%= selected("",PresetID) %>>-</option>
                  <% For i_preset=0 to totPreset %>
                  <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %> - <%= arrPreset(2,i_preset) %></option>
                  <% Next %>
                </select></td>
            </tr>
            <tr>
              <th  class="text-right hidden-xs"><%= rowCount %>&nbsp;
                <% rowCount=rowCount+1 %></th>
              <th>Nuovi criteri <%= etiKeywords %></th>
              <td><% If CriterioIDsel=0 Then %>
                <textarea name="CriterioNome" cols="" rows="10" class="form-control"><%=CriterioNome %></textarea>
                <% Else %>
                <input class="form-control" name="CriterioNome" type="text" value="<%=CriterioNome %>">
                <% End If %></td>
            </tr>
            <% If ModMultiLingua=True AND cnfSEOPresetLang = True Then %>
            <tr>
              <th  class="text-right hidden-xs"><%= rowCount %>&nbsp;
                <% rowCount=rowCount+1 %></th>
              <th><%= etiLang %></th>
              <td><select name="CriterioLang">
                  <% For lang_i=1 to LangMax  
          If eval("lang"& lang_i) Then %>
                  <option value="<%= lang_i %>" <%= selected(CriterioLang,lang_i) %>><%= ltxt(lang_i) %></option>
                  <%
         End If 
      Next
%>
                </select></td>
            </tr>
            <tr>
              <th  class="text-right hidden-xs">&nbsp;</th>
              <th>&nbsp;</th>
              <td>&nbsp;</td>
            </tr>
            <% End If %>
</table></div><div align="center">
          <input type="hidden" value="<%= ParamBack %>" name="ParamBack" />
                <input type="hidden" value="<%= CriterioIDsel %>" name="CriterioID" />
                <input type="hidden" value="<%= azione %>" name="azione" />
                
                  <button class=" btn btn-primary" type="submit" ><%= BtnSalvaDati %></button>
                </div></td>
            </tr>
          
        </form> </div><!--//table-responsive -->
      </div>
      <!--// tab-content--> 
      
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" --><!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
