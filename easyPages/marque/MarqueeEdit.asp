<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/function/fncFileManager.asp"-->
<!--#include virtual="/pagine/inc/marquee_inc.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If

ModuloID = 1

bcLiv2 = EtiAvanzate

Function ExtendedChar(str)
	'**** Attenzione! Per funzionare il Page Encoding deve essere UTF-8
	Dim stringa
	stringa = str
	stringa = replace(stringa,"à","&agrave;")
	stringa = replace(stringa,"è","&egrave;")
	stringa = replace(stringa,"é","&eacute;")
	stringa = replace(stringa,"ì","&igrave;")
	stringa = replace(stringa,"ù","&ugrave;")
	stringa = replace(stringa,"ò","&oacute;")
	'stringa = replace(stringa,"'","&#8217;")
	ExtendedChar = stringa
END Function


Dim etiCampo 
Dim FileTxtFolder, FileTxtNome, FileTxtTesto
Dim bg
Dim i

bg = "bg1"
FileTxtFolder = "/easyUp/"
FileTxtNome = "marquee_inc.asp"

If opzTestoScorrevoleTotCampi>1 Then 
	TitoloPagina = "Date modulo Visite"
	etiCampo = "Data"
Else
	TitoloPagina = "Testo scorrevole"
	etiCampo = "Testo"
End If

If Request("modifica")="1" Then
	bg = "bg3"
	If opzTestoScorrevoleTotCampi>1 Then		'campi multipli
		FileTxtTesto = FileTxtTesto & "Dim claim("&opzTestoScorrevoleTotCampi&")" & vbcrlf
		FileTxtTesto = FileTxtTesto & "Dim marquee("&opzTestoScorrevoleTotCampi&")" & vbcrlf
		For i=1 To opzTestoScorrevoleTotCampi
		  claim(i) = ExtendedChar(Request("testo"&i))
		  If claim(i)<>"" Then
			  FileTxtTesto = FileTxtTesto & "claim("&i&") = """& claim(i) & """"& vbcrlf
		  Else
			  FileTxtTesto = FileTxtTesto & "claim("&i&") = """"" & vbcrlf
		  End If
		  FileTxtTesto = FileTxtTesto & "marquee("&i&") = """& claim(i) & """"& vbcrlf
		Next
	Else									'multilingua
		FileTxtTesto = FileTxtTesto & "Dim claim("& LangMax &")" & vbcrlf
		FileTxtTesto = FileTxtTesto & "Dim marquee" & vbcrlf
		For i=1 to LangMax
			If eval("lang"&i)=True Then
				claim(i) = ExtendedChar(Request("testo"&i))
				If claim(i)<>"" Then
					claim(i) = replace(claim(i),vbcrlf,"<br />")
					FileTxtTesto = FileTxtTesto & "claim("&i&") = """& claim(i) & """"& vbcrlf
				Else
					FileTxtTesto = FileTxtTesto & "claim("&i&") = """"" & vbcrlf
				End If
			End If
		Next
		FileTxtTesto = FileTxtTesto & "marquee = claim(lang)" & vbcrlf
	End If
	'Scrivi file
	FileTxtTesto = "<%" & vbcrlf & FileTxtTesto & "%" & ">"
	ScriviTesto FileTxtFolder, FileTxtNome, FileTxtTesto, 0
End If 


pageMetaTitle = CDSN & " "& etiPDC&": " & bcLiv2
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
      <div class="text-right mb-3"><a class="btn btn-light" href="/easyPages/marque/MarqueePreview.asp" target="_blank"><%= etiAnteprima %></a>&nbsp;&nbsp;&nbsp;&nbsp;<a class="btn btn-light" href="/easyPages/setup/GestPages.asp"><%= BtnBack %></a></div>
      <form action="<%= ThisPage %>" method="post">
        <table class="table table-sfondo" width="100%" align="center" cellpadding="2" cellspacing="1">
          <% If opzTestoScorrevoleTotCampi>1 Then %>
          <% For i=1 To opzTestoScorrevoleTotCampi %>
          <tr>
            <td align="center" class="label"><%= etiCampo %>&nbsp;<%= i %></td>
            <td align="left"><input type="text" name="testo<%= i %>" value="<%=claim(i)%>" class="datepicker" size="48"  /></td>
          </tr>
          <% Next %>
          <% Else %>
          <% For i=1 To LangMax 
		  		If eval("lang"& i)= True Then   
		  		 claim(i) = replace(claim(i),"<br />",vbcrlf)
			    End If
			%>
          <% If eval("lang"&i)=True Then %>
          <tr>
            <td  class="label"><%= etiCampo %></td>
            <td width="30" align="center" ><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" alt="<%= ltxt(i) %>" title="<%= ltxt(i) %>" /></td>
            <td><textarea name="Testo<%= i %>" cols="70" rows="10"><%=claim(i)%></textarea></td>
          </tr>
          <% End If %>
          <% Next %>
          <% End If %>
        </table>
        <div align="center">
          <input name="modifica" type="hidden" value="1" />
          <button type="submit" class="btn btn-primary"><%= btnInvia %></button>
        </div>
      </form>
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