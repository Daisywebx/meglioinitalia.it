<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncSEO.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<% 
If TipoUtente<Redazione Then 
	Response.Redirect "/entra"
End If
ModuloID = 2
bcLiv2 = EtiKeywords
UrlTutorial = "https://www.aldersoft.com/it/Pages/seo/04A-1/index.html"

Dim SchedaID, SchCod, SchFotoM
Dim SchNome, SchAnteprima, SchSlug, SchMetaDescr, SchKeywords
Dim SchVisibile, SchNomePub
Dim PresetID
Dim SQL, rs
Dim conta, i
Dim arrTmp
Dim ParamBack
Dim Tabsel
 
Tabsel = 9

ReDim SchNome(LangMax)
Redim VarNome(LangMax)
ReDim SchSlug(LangMax)
Redim SchKeywords(LangMax)
Redim SchMetadescr(LangMax)
Redim SchAnteprima(LangMax)
Redim SettoreNome(LangMax)
Redim CatNome(LangMax)
Redim SubcatNome(LangMax)

SchedaID = FixNumInt(Request("SchedaID"),0)
If SchedaID = 0 Then SchedaID = FixNumInt(Request("ID"),0)
VarNome(LangPred) = request("VarNome")
PresetID = FixNumInt(Request("preset"),0)

Dim preset2, arrPreset2
preset2 = Request("preset")
If instr(preset2,",")>0 Then
  arrPreset2 = split(preset2,",")
  PresetID = FixNumInt(arrPreset2(0),0)
End If
If PresetID=0 Then PresetID = Request.Cookies("PresetID")


For i=1 to LangMax
  If Eval("lang"&i)=True Then
	SchKeywords(i) = Left(FixTesto(request("SchKeywords"&i)),300)
	SchMetadescr(i) = Left(FixTesto(request("SchMetadescr"&i)),600)
	SchNome(i) = FixTesto(request("SchNome"&i))
	SchSlug(i) = FixTesto(request("SchSlug"&i))
	If SchSlug(i)<>"" Then
		SchSlug(i) = CreaSlug(SchSlug(i))
	Else
		SchSlug(i) = CreaSlug(VarNome(LangPred)  & " " & SchNome(i))
	End If
  End If
Next

'*** Verifica dati e backpage
If IsNull(VarNome) OR IsEmpty(VarNome) Then VarNome = ""
If IsNull(SchKeywords) Then SchKeywords = ""
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ActiveLang")
ParamBack = ParamPagina(ParamBack, "back")
ParamBack = ParamPagina(ParamBack, "backpage")
ParamBack = ParamPagina(ParamBack, "save")
ParamBack = ParamPagina(ParamBack, "mod")
ParamBack = replace(ParamBack,"?","")
If Request("save")="1" Then ParamBack =  Request("ParamBack")
If Request("back")="key" OR Request("back")="SEO" Then
	backpage = "/easyTop/SEORiepilogo.asp?mod=2&bolcerca=1" & ParamBack & "&lang=" & ActiveLang
Else
	backpage = "SchedeElenco.asp?" & ParamBack
End If

ConnectionApri()
If tokenSEO <> "" Then CreaSEOPresetAttiviArr(0)
'****Aggiorna DB
If Request("save")="1" Then
	Set rs = Server.CreateObject("ADODB.Recordset")
	'***Verifica duplicati slug
	'***ATTENZIONE! Le funzioni di "pulizia" (CreaSlug, FixTesto...) sono richieste in caso di importazione dati
	For i=1 to LangMax
  		If Eval("lang"&i)=True Then
		  SQL = "SELECT COUNT(SchedaID) AS Conta FROM CatSchede WHERE SchedaID<>"& SchedaID &" AND SchSlug"& suffix(i) &"='" & CreaSlug(SchSlug(i)) &"'"
'		  Response.Write(SQL& "<br>")
'		  Response.End
		  rs.Open SQL, Connection
		  conta = cdbl(rs("conta"))
		  rs.close
		  
		  If conta>0 Then
			  SchSlug(i) = SchSlug(i) & "~" & SchedaID
		  End If  
	  
		  SQL = "UPDATE CatSchede SET SchNome"& suffix(i) &"='"& FixTesto(SchNome(i)) &"', SchSlug"& suffix(i) &"='"& CreaSlug(SchSlug(i)) &"', SchKeywords"& suffix(i) &"='"& FixTesto(SchKeywords(i)) &"', SchMetaDescr"& suffix(i) &"='"& FixTesto(SchMetaDescr(i)) &"'"
		  SQL = SQL & " WHERE SchedaID=" & SchedaID
'		  Response.Write(SQL & "<br>")
'		  Response.End
		  Connection.Execute SQL
		End If
	Next
	Set rs = Nothing
	ConnectionChiudi()
  Response.Cookies("PresetID") = PresetID
	If errore=0 AND request("back")="key" OR  request("back")="SEO" Then 
		Response.Redirect backpage
		Response.End
	End If
End If

If Request("error")="1" Then
	azione = "correggi"
Else
	azione = "modifica"
End If

If azione="modifica" Then
	SQL = "SELECT SchCod,Categoria.CategoriaCOD, SchFotoM, SchVisibile" 
For i=1 to Langmax	
	If Eval("lang"&i)=True Then
		SQL = SQL & ", SchNome"& suffix(i) & ", SchKeywords"& suffix(i) &", SchMetadescr"&suffix(i) & ", SchAnteprima"&suffix(i) & ", SchSlug"&suffix(i)& ", SettoreNome"&suffix(i)& ", CatNome"&suffix(i)& ", SubcatNome"&suffix(i)& ", VarNome"&suffix(i)
	End If
Next
	SQL = SQL & " FROM ((Settore RIGHT JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID) RIGHT JOIN ((CatSchede LEFT JOIN Varianti ON CatSchede.VariantiID=Varianti.VariantiID ) LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID) ON Categoria.CategoriaID = CatSchede.CategoriaID)"
	SQL = SQL & " WHERE CatSchede.SchedaID=" & SchedaID
'	Response.Write(SQL & "<br>")
'	Response.End
	ConnectionApri()
	Set rs = Server.CreateObject("ADODB.Recordset")
	rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
	If rs.EOF then
		errorform "La scheda selezionata non &egrave; presente nell'elenco.", backpage
	Else
		SchCod = rs("SchCod") 
		CategoriaCOD = rs("CategoriaCOD")
		SchFotoM = rs("SchFotoM")
		SchVisibile = rs("SchVisibile")
		For i=1 to LangMax
		  If Eval("lang"&i)=True Then
			SchNome(i) = rs("SchNome" & suffix(i))
			SchSlug(i) = rs("SchSlug" & suffix(i))
			SchKeywords(i) = rs("SchKeywords"&suffix(i))
			SchMetadescr(i) = rs("SchMetadescr"&suffix(i))
			SchAnteprima(i) = rs("SchAnteprima"&suffix(i))
			If SchSlug(i)="" OR IsNull(SchSlug(i)) Then SchSlug(i) = rs("SchNome" & LangAreaPred)
			If SchSlug(i)="" OR IsNull(SchSlug(i)) Then SchSlug(i) = rs("SchCod")
			SettoreNome(i) = rs("SettoreNome"&suffix(i))
			CatNome(i) = rs("CatNome"& suffix(i))
			SubcatNome(i) = rs("SubcatNome"& suffix(i))
			VarNome(i) = rs("VarNome"& suffix(i))
		  End If
		Next
	End If   'rs.EOF
	rs.close
	set rs = Nothing
End If   'azione modifica

ConnectionChiudi()

TitoloPagina = "Criteri SEO - " & SchNome(LangPred)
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
<script src="/easyTop/assets/gestioneSEO.js"></script>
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
	If errore>0 Then
		Response.Write("<div class=""alert alert-danger"">" & MsgErrore & "</div>")
	End If
	conta = 1
	If request("save")="1" Then 
    	Response.Write("<div class=""alert alert-info""><p>La scheda è stata aggiornata</p></div>")
     End If %>
        
          <% If ModMultiLingua=True Then %>
          <ul class="nav nav-tabs" id="myTab" role="tablist">
            <%
            For i = 1 to LangMax
              If eval("lang"& i)= True Then 
              %>
              <li class="nav-item" role="presentation"><button class="nav-link link-dark<%= FncItemActive( i, ActiveLang) %>" data-bs-toggle="tab" data-bs-target="#tabs-<%= i %>" type="button" role="tab" aria-controls="tabs-<%= i %>" aria-selected="true"><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" alt="<%= ltxt(i) %>" width="20" height="20"  title="<%= ltxt(i) %>" />&nbsp;<%= ltxt(i) %></button></li>
              <% 
              End If
            Next 
            %>
          </ul>
           
          <% End If 'ModMultiLingua=True %>
         
          
    <div class="row">
    <div class="col-sm-10">
      <form action="<%= ThisPage() %>" method="post" name="FrmSchedaSEO" id="FrmSchedaSEO">
      <div class="tab-content" id="tabs">
      <%  
		 '***Inizio loop lingue
      For i = 1 to LangMax
        If eval("lang"& i)= True Then   
          conta = 1
          SchNomePub = Trim(VarNome(LangPred) & " "& SchNome(i))
          NomeCategoriaFull = SettoreNome(i)
          If CatNome(i)<>SettoreNome(i) Then 	NomeCategoriaFull = NomeCategoriaFull &"-"&CatNome(i)  
          If SubCatNome(i)<>"" Then NomeCategoriaFull = NomeCategoriaFull &"-"&CatNome(i)&"-"& SubcatNome(i) 
          %>
        <div class="tab-pane fade <%= FncMenuActive( i, ActiveLang) %> clearfix" id="tabs-<%= i %>" role="tabpanel" aria-labelledby="tabs-<%= i %>" tabindex="0">
          <p><%= etiLinguaAttiva %>: <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>"  /> <strong><%= FixUppercase(UCASE(ltxt(i))) %></strong></p>
          <div class="no-table-mobile">
          <table cellpadding="2" cellspacing="1" class="table table-bordered">
          <tr>
              <th width="50" nowrap="nowrap" class="hidden-xs text-right"><%=conta%> <% If ModLingue>1 Then %>.<%= i %><% End If %>
              <% conta=conta+1 %></th>
              <th class="th-label"><%= etiSEO1 %></th>
              <td width="40%"><textarea id="SchKeywords<%= i %>" class="form-control" name="SchKeywords<%= i %>"  style="width:100%;" rows="2"><%= SchKeywords(i) %></textarea>
              <% 'CheckLunghezzaTesto "SchKeywords"& LangArea, 100 %>
              </td>
              <td nowrap="nowrap"><% If tokenSEO<>"" Then %>
              
              <select id="SEOpreset1_SchKeywords<%= i %>" name="preset" size="1" class="form-control" style="max-width:250px; display:inline-block;"> 
                  <option value="0" <%= selected("",PresetID) %>><%= lScegli %></option>
                  <% For i_preset=0 to totPreset %>
                  <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
                  <% Next %>
                  </select>
              <button id="btnSEO1-<%= i %>"  class="btn btn-danger" type="button"><%= etiCrea %> &nbsp;<%= etiSEO1 %></button>
              <button id="btnPermutaSEO1-<%= i %>" onclick="swapFromText('<%= SchKeywords(i) %>', '<%= etiSEO1 %>', <%= i %>, 'SchKeywords')" class="btn btn-info" title="Riordina &nbsp;<%= etiSEO1 %>" type="button"><i class="fas fa-random fa-lg"></i></button>
              <p id="SEOesito1_SchKeywords<%= i %>" class="bg-warning bg-opacity-25"></p>
              <% End If %>
              <% If langPred=1 Then %>
              <p class="help-text piccolo">Questo testo compare nella <strong>prima riga dello snippet</strong>.<br>
                  Usa sempre<strong> criteri suggeriti da Google</strong> !</p>
              <% Else %>
              <p class="help-text piccolo">This criteria will be shown in the <strong>first line of the snippet</strong>.<br>
                  Always use criteria <strong>as seen in Google </strong>!</p>
              <% End If %>
              
              </td>
          </tr>
          <tr>
              <th width="50" nowrap="nowrap" class="hidden-xs text-right"><%=conta%><% If ModLingue>1 Then %>.<%= i %><% End If %>
              <%conta=conta+1%></th>
              <th ><%= etiSEO2 %></th>
              <td><textarea name="SchMetaDescr<%= i %>" rows="3" id="SchMetaDescr<%= i %>" class="form-control" style="width:100%;"><%= SchMetaDescr(i) %></textarea>
              <%' CheckLunghezzaTesto "MetaDescr"& i, 250 %>
              <p class="text-muted form-static"><%= SchAnteprima(i) %></p>
              
              </td>
              <td nowrap="nowrap"><% If tokenSEO<>"" Then %>
              <select id="SEOpreset2_SchMetaDescr<%= i %>" name="preset" size="1" class="form-control" style="max-width:250px;display:inline-block;">
                  <option value="0" <%= selected("",PresetID) %>><%= lScegli %></option>
                          <% For i_preset=0 to totPreset %>
                  <option value="<%= arrPreset(0,i_preset) %>" <%= selected(arrPreset(0,i_preset),PresetID) %>><%= arrPreset(1,i_preset) %></option>
                  <% Next %>
              </select>
              <button id="btnSEO2-<%= i %>"  class="btn btn-warning" type="button"><%= etiCrea %> &nbsp;<%= etiSEO2 %></button>
              <button id="btnPermutaSEO1-<%= i %>"  onclick="swapFromText('<%= SchMetaDescr(i) %>', '<%= etiSEO2 %>', <%= i %>, 'SchMetaDescr')" class="btn btn-info" title="Riordina &nbsp;<%= etiSEO2 %>" type="button"><i class="fas fa-random fa-lg"></i></button>

              <p id="SEOesito2_MetaDescr<%= i %>" class="bg-warning bg-opacity-25"></p>
              <% End If %>
              <% If langPred=1 Then %>
              <p class="help-text piccolo">Questo testo compare nella <strong>parte inferiore dello snippet</strong>.<br>
              Inserisci una frase iniziale (<strong>incipit</strong>) per rendere il tuo <strong>snippet interessante</strong>, che illustri in poche parole cosa troverà nel tuo sito.</p>
              <% Else %>
              <p class="help-text piccolo"> Write a short phrase (no more than 100 characters) that contains the <strong>SEO criteria</strong> you want.</p>
              <% End If %></td>
          </tr>
          <tr>
              <th width="50" nowrap="nowrap" class="hidden-xs text-right"><%=conta%><% If ModLingue>1 Then %>.<%= i %><% End If %>
              <% conta=conta+1%></th>
              <th ><%= lTitolo %> / <%= EtiScheda %></th>
              <td><input name="SchNome<%= i %>" class="form-control" type="text" value="<%= SchNome(i) %>" size="30"> <% If opzVarianti = True Then %> <span class="form-control-static"><span class="hidden-xs">&nbsp;&nbsp; </span><%= VarNome(LangPred) %></span><% End If %><br>
              </td>
              <td><span class="form-control-static"><%= NomeCategoriaFull %></span>&nbsp;</td>
          </tr>

          <tr>
              <th width="50" nowrap="nowrap" class="hidden-xs text-right"><%=conta%><% If ModLingue>1 Then %>.<%= i %><% End If %>
              <%conta=conta+1%></th>
              <th ><%= etiURLRewrite %></th>
              <td><input name="SchSlug<%= i %>" type="text" class="form-control" value="<%= SchSlug(i) %>" size="30"></td>
              <td><em><%= CreaLinkStore(NomeCategoriaFull, CategoriaCOD, 1, SchSlug(i), SchedaID, i) %></em></td>
          </tr>
      </table>
          </div><!--//no-table-mobile-->
        </div><!-- //tab-pane -->
              
          <% 
        End If 
      Next
			%>
      </div>
      <div class="text-center">
        <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
        <input type="hidden" name="SchedaID" value="<%= SchedaID %>" />
        <input type="hidden" name="VarNome" value="<%= VarNome(LangPred) %>" />
        <input type="hidden" name="save" value="1" />
        <input type="hidden" name="back" value="<%= request("back") %>" />
        <button class="btn btn-primary" type="submit"><%= BtnSalvaDati %></button>
      </div>
    </form>

        </div><!--//col-->
        <div class="col-sm-2 pt-3"><% If SchFotoM<>"" Then %><img src="/easyUp/store/square/<%= SchFotoM %>" class="img-fluid" style="max-width:200px;"><% End If %></div><!--//col-->
          
          </div><!--//row-->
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
<!-- #BeginEditable "scripting" --> 
<script>
function submitform(lingua)
{
  document.FrmSchedaSEO.newlang.value = lingua
  document.getElementById("FrmSchedaSEO").submit();
} 
<% 
For i = 1 to LangMax
	If eval("lang"& i)= True Then   
		CreaBtnSEO1 "SchKeywords"& i, i
		CreaBtnSEO2 "SchMetaDescr"& i, i 
	End If
Next
%>

<% For i = 1 to LangMax %>
    $('#SEOpreset1_SchKeywords<%= i %>').change(function() {
      document.getElementById('SEOpreset2_SchMetaDescr<%= i %>').value = document.getElementById('SEOpreset1_SchKeywords<%= i %>').value;
    });
<% Next %>

</script> 
<!-- #EndEditable -->
</body>
<!-- #EndTemplate --></html>
