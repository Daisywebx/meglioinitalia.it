<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/cnfstore.asp"-->
<!--#include virtual="/easyUsers/setup/cnfUsers.asp"-->
<% 
If TipoUtente<Redazione Then
	Response.Redirect "/entra"
End If 

ModuloID = 2
bcLiv2= "Invia una mail promozionale: "


Dim SchedaID
Dim SchNome, SchedaIco
Dim SchCod, SchDescr, SchDescrNoTAg, SchNote
Dim SchFoto, SchIco
Dim VarNome
Dim SQL, rs
Dim SQTipoUtenteEti, rstipo
Dim arrAnag, i_anag
Dim TipoUtenteSel
Dim TabSel
Dim Paramback

TabSel = 10
TipoUtenteSel = 999
SchedaID = Request("SchedaID")
If IsNull(SchedaID) OR IsNumeric(SchedaID)=False Then SchedaID = ""
ParamBack = ParamPagina(Request.QueryString, "SchedaID")
ParamBack = ParamPagina(ParamBack, "ID")
ParamBack = ParamPagina(ParamBack, "save")


SQL = "SELECT CatSchede.*, Varianti.VarNome"&LangAreaPred &", Varianti.VarImg"
SQL = SQL & ", Categoria.CatNome"&LangArea &", Catdescr"& LangArea &", Settore.SettoreNome"& LangArea  &", SottoCategoria.SubCatNome" & LangArea & ", Settore.SettoreDescr" &LangArea
If lang<>LangPred Then
	SQL = SQL & ", Varianti.VarNome"& LangAreaPred&", Categoria.CatNome" &LangAreaPred& ", Catdescr" &LangAreaPred& ", Settore.SettoreNome"& LangAreaPred &", SottoCategoria.SubCatNome"& LangAreaPred & ", Settore.SettoreDescr"&LangAreaPred
End If
'If CnfStoreCategorieParamOpz = True Then
	'SQL = SQL & ", CatSchedexParametriOpz.* FROM (((("
'Else
	SQL = SQL & " FROM ((("
'End If
SQL = SQL & " Varianti RIGHT JOIN CatSchede ON Varianti.VariantiID = CatSchede.VariantiID) LEFT JOIN (Settore RIGHT JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID) ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN TblRelazioni ON CatSchede.SchedaID = TblRelazioni.SchedaID) LEFT JOIN SottoCategoria ON CatSchede.SubcatID = SottoCategoria.SubcatID "
'If CnfStoreCategorieParamOpz = True Then
	'SQL = SQL & ") LEFT JOIN CatSchedexParametriOpz ON CatSchede.SchedaID = CatSchedexParametriOpz.SchedaID"
'End If
SQL = SQL & " WHERE CatSchede.SchedaID="& SchedaID
If SchDataVedi = True Then
	SQL = SQL  & " AND SchDataInizio<= Curdate()  AND SchDataFine>" & strDate
End If

ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
If rs.EOF Then 
	conta = -1
Else
	SubcatID = rs("SubCatID")
	If SubcatID<>"" AND SubcatID<>0 AND IsNull(SubcatID) Then 
		CategoriaID = rs("SubCatID")
	Else
		CategoriaID = rs("CategoriaID")
	End If	
	
	VarNome = rs("VarNome"& LangAreaPred)
	SettoreNome = rs("SettoreNome"& LangArea)
	If SettoreNome = "" OR IsNull(SettoreNome) Then
		SettoreNome= rs("SettoreNome" & LangAreaPred)
	End If
	CategoriaNome = rs("CatNome" &LangArea)
	If CategoriaNome = "" OR IsNull(CategoriaNome) Then
		CategoriaNome= rs("CatNome" & LangAreaPred)
	End If
	SubcatNome = rs("SubCatNome" & LangArea)
	If SubcatNome = "" OR IsNull(SubcatNome) Then
		SubcatNome= rs("SubCatNome" & LangAreaPred)
	End If
	
	SchCod = rs("SchCod")
	SchNome = rs("SchNome"& LangArea)
	If SchNome = "" OR IsNull(SchNome) Then
		SchNome= rs("SchNome" & LangAreaPred)
	End If
	SchPrezzo = FixDecimal4Calc(rs("SchPrezzo"),-1)
	SchSconto = FixDecimal4Calc(rs("SchSconto"),-1)
	SchFoto = rs("SchFoto")
	SchIco = rs("SchFotom")
	If SchIco<>"" AND Not IsNull(SchIco) Then 
		SchedaIco = BoxIcoPerc &  SchIco
	End If
	SchDescr = rs("SchDescr"& LangArea)
	If SchDescr = "<p>&#160;</p>" Then SchDescr=Replace(SchDescr, "<p>&#160;</p>", "")
	If SchDescr = "" OR IsNull(SchDescr) Then
		SchDescr= rs("SchDescr" & LangAreaPred)
	End If
	If SchDescr<>"" AND Not IsNull(SchDescr) Then 
		SchDescr = Fixtesto(SchDescr)
		SchDescr = FncDescrBreve(SchDescr,80)
		'SchDescr = FixDatiInput(SchDescr)
		'SchDescr = SchDescr & " ..."
	End If
'	MisureID = rs("MisureID") '  uguale per tutti gli articoli
'	SchTaglie = rs("SchTaglie")
'	CartellaID = rs("ColoriCartellaID")
'	For i=1 to 3
'		'CampoTesto(i) = Trim(rs("SchTxt" & i))
'		CampoTesto(i) = Trim(rs("SchTxt" & i & "_" & LangArea))
'		CampoNum(i) = rs("SchNum" & i)
'		CampoBool(i) = rs("SchBool" & i)
'		CampoUrl(i) = rs("SchUrl" & i)
'	Next
'	'**** ParamOpz
'	If CnfStoreCategorieParamOpz = True Then
'	  For i = 0 To 9
'		  If rs("Param"&i)=True Then
'			  DescrParamOpz = DescrParamOpz & "," & i
'		  End If
'	  Next
'	  If DescrParamOpz<>"" Then DescrParamOpz = right(DescrParamOpz, len(DescrParamOpz)-1)
'	End If
End If 'rs.EOF
rs.Close
Set rs = Nothing 

'*** array tipoUtente
arrAnag = CreaArrayUtente(2, TipoUtente, "")

TitoloPagina = "<em>"& bcLiv2 &"  </em> " & SchNome
pageMetaTitle = CDSN & " " & etiPDC & ": " & bcLiv2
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
<script language="JavaScript">
<!--
 function InviaModulo() {
	var form = document.FrmContatti;
	var messaggio = form.messaggio;
	var TipoUtenteSel = form.TipoUtenteSel;
	var email = form.email;
	if ( messaggio.value.length<1) {
	 alert("Per proseguire, inserisci il testo del messaggio.");
	 messaggio.focus();
	 return false;
	}	
//	else if ((email.value == "") || (email.value == "undefined")) {
//	   alert("Per proseguire, digita la tua e-mail.");
//	   email.focus();
//	   return false;
//	}		
//	 else if (!email_reg_exp.test(email.value) || (email.value == "") || (email.value == "undefined")) {
//	   alert("L'indirizzo email inserito non sembra corretto.");
//	   email.select();
//	   return false;
//	}
	
	else if(TipoUtenteSel.selectedIndex==0 && ((email.value == "") || (email.value == "undefined")) ){
	  alert('Occorre selezionare almeno un destinatario');
	  email.focus();
	  return false;
	 }

	
	 //INVIA IL MODULO
	  else {
		 form.submit();
	  }
  }
//-->
</script>
<!-- InstanceEndEditable -->
</head><body class="<%= cssBodyClass %>">
<div id="pagewrap"> 
  <!--#include virtual="/easyAdmin/dashboard/inc/AdmSidebar_inc.asp" -->
  <div id="page-cont"> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmHeader_inc.asp" --> 
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmTitolo_inc.asp" --> 
    <!-- Main Content -->
    <div id="contenuto" class="<%= cnfAdminStileGriglia %>"> <!-- InstanceBeginEditable name="contenuto" -->
      <div class="tabbox"> 
        <!--#include virtual="/easyAdmin/dashboard/nav/TabBoxGen_inc.asp"-->
        <div class="tab-content">
          <% If Request.QueryString("conferma")="true" Then %>
          <div class="alert alert-success">
            <p>L'annuncio è stato spedito.</p>
          </div>
          <% End If %>
          <% If SchedaID="" Then %>
          <div class="alert alert-warning">
            <p>Nessuna scheda trovata</p>
          </div>
          <% Else %>
          <div class="row"> 
          <div class="col-sm-9">
          <div class="alert alert-warning">
            <p><strong>Attenzione! <br />
              E' obbligatorio indicare una e-mail
              <% If ModUsers=True Then %>
              oppure selezionare una lista di utenti dall'elenco
              <% End If %>
              </strong>.  </p>
          </div>
          <form action="/easyStore/InfoEmailSendConferma.asp" method="post" name="FrmContatti" id="FrmContatti">
            <table width="100%" cellspacing="1" cellpadding="4" class="table table-bordered">
              <tr>
                <th>Destinatario</th>
                <td><div class="row">
                    <div class="col-sm-6">
                      <label>Indirizzo Email</label>
                      <br>
                      <input class="form-control" name="email" id="email" type="text" value="<%= Trim(Request.Form("EmailCliente")) %>" size="50" />
                    </div>
                    <div class="col-sm-1">
                      <% If ModUsers=True Then %>
                      <br>
                      <br>
                      <strong>oppure</strong>
                      <% End If ''ModUsers %>
                    </div>
                    <div class="col-sm-5">
                      <label><%= etiTipoUtente %></label>
                      <br>
                      
    <select name="TipoUtenteSel" >
      <option value="999" <%= selected (TipoUtenteSel, 999) %>>-</option>
      <% 
	  For i_anag=0 to Ubound(arrAnag,2)	
		%>
        <option value="<%= arrAnag(0,i_anag) %>" <%= selected (TipoUtenteSel, arrAnag(0,i_anag)) %>><%=   arrAnag(1,i_anag) %></option>
      <% Next%>
    </select></div>
                  </div></td>
              </tr>
              <% If ModUsers=True Then %>
              <% End If ''ModUsers %>
              <tr>
                <th>Oggetto</th>
                <td><input class="form-control" name="oggetto" id="oggetto" type="text" value="<%= Trim(Request.Form("oggetto")) %>" size="50" /></td>
              </tr>
              <tr>
                <th><%= LMessaggio %></th>
                <td><textarea rows="2" cols="80" name="messaggio" id="messaggio"><%= Trim(Request.Form("Messaggio")) %></textarea></td>
              </tr>
              <tr>
                <td colspan="2" class="text-center"><input name="VarNome" type="hidden" value="<%= VarNome %>" />
                  <input name="SettoreNome" type="hidden" value="<%= SettoreNome %>" />
                  <input name="CategoriaNome" type="hidden" value="<%= CategoriaNome %>" />
                  <input name="CategoriaID" type="hidden" value="<%= CategoriaID %>" />
                  <% If SubcatNome<>"" Then %>
                  <input name="SubcatNome" type="hidden" value="<%= SubcatNome %>" />
                  <% End If %>
                  <input name="SchNome" type="hidden" value="<%= SchNome %>" />
                  <% If SchDescr<>"" Then %>
                  <input name="SchDescr" type="hidden" value="<%= SchDescr %>" />
                  <% End If %>
                  <input name="SchedaIco" type="hidden" value="<%= SchedaIco %>" />
                  <input name="SchedaID" type="hidden" value="<%= SchedaID %>" />
                  <input name="SchCod" type="hidden" value="<%= SchCod %>" />
                  <% If SchPrezzo>0 Then %>
                  <input name="SchPrezzo" type="hidden" value="<%= SchPrezzo %>" />
                  <% End If %>
                  <% If SchSconto>0 Then %>
                  <input name="SchSconto" type="hidden" value="<%= SchSconto %>" />
                  <% End If %>
                  <input name="ParamBack" type="hidden" value="<%= ParamBack %>">
                  <button class="btn btn-primary" onclick="InviaModulo()" type="button"><%= BtnSubmit %></button></td>
              </tr>
            </table>
          </form></div>
          <div class="col-sm-3">
            <% If SchedaIco<>"" Then %>
            <a href="/easyStore/SchedeVedi.asp?id=<%= SchedaID %>"><img class="img-fluid" src="<%= SchedaIco %>" alt="<%= SchNome %>" title="<%= SchNome %>" /></a>
            <% End If ''SchedaIco %>
 <span class="piccolo"><%= SettoreNome %> - <%= CategoriaNome %>
              <% If SubcatNome<>"" Then %>
              <%= SubcatNome %>
              <% End If %>
              </span> <h4 class="media-heading">
              <% If SchCod<>"" Then %>
              <%= SchCod %>&nbsp;
              <% End If %>
              <strong><%= SchNome %></strong></h4>
            <% If SchDescr<>"" Then %>
            <%= SchDescr %>
            <% End If ''SchDescr %>
            <% If SchPrezzo>0 Then %>
            <p><%= etiPrezzo %>:&nbsp;&nbsp <strong><%= SchPrezzo %> &#8364;</strong>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
              <% If SchSconto>0 Then %>
              <%= etiSconto %>: <%= SchSconto %> &#8364;
              <% End if%>
            </p>
            <% End if
			If VarNome<>"" Then %>
            <p><%= EtiVariante %>:&nbsp;&nbsp;<strong><%= VarNome %></strong></p>
            <% End If ''SchNome %>
          </div></div><!--//row-->
          
          <% End If '''SchedaID<>"" %>
        </div>
        <!--content--></div>
      <!--tab--> 
      <!-- InstanceEndEditable --> </div>
    <!-- //contenuto -->
    <div id="note" class="<%= cnfAdminStileGriglia %>"><!-- InstanceBeginEditable name="note" -->&nbsp;<!-- InstanceEndEditable --></div>
    <!--#include virtual="/easyAdmin/dashboard/inc/AdmFooter_inc.asp" --> 
  </div>
  <!--//page-cont--> 
</div>
<!--pagewrap--> 
<!--#include virtual="/easyAdmin/dashboard/inc/AdmJavascript_inc.asp"--> 
<!-- InstanceBeginEditable name="scripting" -->&nbsp;<!-- InstanceEndEditable -->
</body>
<!-- InstanceEnd --></html>
