<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyAdmin/connections/ConnApri_inc.asp"-->
<%
ModuloID = 6
TitoloPagina = CDominio & " Eventi"

Dim html
Dim url
Dim objXML
Dim blnLoaded
Dim objNodeList
Dim objNode, objNode2
Dim strTitle, strURLFeed, defaultDescriptioniption
Dim StileFeed

url = request("url")
PageID = request("PageID")
If url="" Then url = "http://www."& CDSN &"/easyEvents/FeedRSS.asp"
'"http://www.google.com/ig/api?weather=Genova,%20Italy"
'url = "http://www.greatestdivesites.com/xml/rss.www.greatestdivesites.com.en.xml"

If PageID="" OR ISNull(PageID) Then PageID = 655
SELECT CASE PageID
	CASE 654, "654"
	url = "http://www.lnd.it/rss/rsscomSerieD.php"
	StileFeed = "feed654"
	
	CASE 655, "655"
	If TipoUtente=100 Then
		url = "http://www.sergiontano.com/easyGallery/FeedRss.asp"   
	Else
		url = "http://www.lnd.it/rss/rssSerieD.php"
	End If
	StileFeed = "feed655"
	
	CASE Else
	url = "http://www.greatestdivesites.com/xml/rss.www.greatestdivesites.com.en.xml"
	StileFeed = "feed656"
END SELECT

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
  set objNodeList = objXML.getElementsByTagName("channel")
  
  For Each objNode In objNodeList
    For Each objNode2 In objNode.childNodes
  
      Select Case objNode2.nodeName
        Case "title"
          html = html & "<strong>"
          html = html & objNode2.firstChild.nodevalue
          html = html & "</strong>"
        Case "link"
          html = html & "<a target=_blank href="& objNode2.firstChild.nodevalue & ">"
          html = html & objNode2.firstChild.nodevalue
          html = html & "</a>"
        Case "description"
          html = html & "<em>"
          html = html & objNode2.firstChild.nodevalue
          html = html & "</em>"
        End Select
    Next
  Next

  html = html & "<hr />"

  Set objNodeList = objXML.getElementsByTagName("item")
  For Each objNode In objNodeList
    For Each objNode2 In objNode.childNodes
      
      Select Case objNode2.nodeName
        Case "title"
          strTitle = objNode2.firstChild.nodevalue
        Case "link"
          strURLFeed = objNode2.firstChild.nodevalue
        Case "description"
          defaultDescriptioniption = objNode2.firstChild.nodevalue
      End Select
    Next
    
    html = html & "<li><strong><a target=_blank href=" & strURLFeed & ">"
    html = html & strTitle & "</a></strong><br />" & defaultDescriptioniption & "</li>"
    strTitle = ""
    strURLFeed = ""
    defaultDescriptioniption = ""
  Next

  html = "<div id=""feedformat""><ul>"&html&"</ul></div>"
  set objNodeList = Nothing

End if

%>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<title><%= TitoloPagina %></title>
</head>
<body>
<% Response.write (html) %>
</body>
</html>
<!--#include virtual="/easyAdmin/connections/ConnChiudi_inc.asp"-->