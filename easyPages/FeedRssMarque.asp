<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<%
Dim html
Dim url
Dim objXML
Dim blnLoaded
Dim objNodeList
Dim objNode, objNode2
Dim strTitle, strURLFeed, defaultDescriptioniption
Dim OraNews, DataCompleta
Dim datiCompleti

url = "http://www."& CDSN &"/easyPages/FeedRss.asp"
' Creo oggetto DOM XML
Set objXML = Server.CreateObject("msxml2.DOMDocument.3.0")
objXML.async = false
objXML.setProperty "ServerHTTPRequest", True

' validazione del documento XML
objXML.validateOnParse = false 'true
' non conservare spazi
objXML.preserveWhiteSpace = false
blnLoaded = objXML.Load(url)
If Not blnLoaded Then
   html = "Nessun evento da visualizzare"
Else
   Set objNodeList = objXML.getElementsByTagName("item")
   For Each objNode In objNodeList   
     For Each objNode2 In objNode.childNodes
      Select Case objNode2.nodeName
        Case "title"
          strTitle = objNode2.firstChild.nodevalue
        Case "url"
		  strURLFeed = objNode2.firstChild.nodevalue
        Case "description"
          defaultDescriptioniption = objNode2.firstChild.nodevalue
		'Case "pubDate"
'		  DataCompleta  = objNode2.firstChild.nodevalue
      End Select
    Next
	
	defaultDescriptioniption = FncDescrBreve(defaultDescriptioniption, 20)
	'If (DateDiff("h", DataCompleta, Now())<=24) Then  'filtra ultime 24 ore
	'html = html & "<p><strong>" & OraNews & "</strong>"
	html = html & "<li><strong><a target=""_blank"" href=" & strURLFeed & ">"
	html = html & strTitle &"</a></strong><br />"		
	html = html & "<a target=""_blank"" href=" & strURLFeed & ">" & defaultDescriptioniption &"</a></li>"
	'End If
	
    strTitle = ""
    strURLFeed = ""
    defaultDescriptioniption = ""
  Next 
  
	Set objNodeList = objXML.getElementsByTagName("channel")
	For Each objNode In objNodeList
		For Each objNode2 In objNode.childNodes
		
		Select Case objNode2.nodeName
		'    Case "title"
		'    html = html & "<strong>"
		'    html = html & objNode2.firstChild.nodevalue
		'    html = html & "</strong><br />"
		Case "link"
		  html = html & "<p><a target=""_blank"" href="& objNode2.firstChild.nodevalue & ">"
		  html = html & objNode2.firstChild.nodevalue
		  html = html & "</p></a>"
		Case "description"
		 ' html = html & "<image src=""http://img.greatestdivesites.com/img/logotransgd.png"" align=""right"" />"
		  html = html & "<p>"
		  html = html & objNode2.firstChild.nodevalue
		  html = html & "</p>" 
		End Select
		Next
	Next
	html = "<ul class=""menunews"">"& html &"</ul>"
    Set objNodeList = Nothing
End if
%>
<div class="titolonews">Aldersoft Pages</div>
<div id="marqueecontainer" onmouseover="copyspeed=pausespeed" onmouseout="copyspeed=marqueespeed" loop ="-1">
  <div id="vmarquee" style="position: absolute; width: 98%; top: 0pt;"><%= html %> </div>
</div>
