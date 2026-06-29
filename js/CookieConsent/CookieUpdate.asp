
<% 
Response.Cookies("ConsentBasics") = ""
Response.Cookies("ConsentPreferences") = ""
Response.Cookies("ConsentStatistics") = ""     
Response.Cookies("ConsentMarketing") = ""
Response.Cookies("ConsentGeolocalization") = ""

Response.Cookies("cookieConsent") = ""
Response.Cookies("ConsentBasics") = ""
Response.Cookies("ConsentPreferences") = ""
Response.Cookies("ConsentGeolocalization") = ""
Response.Cookies("ConsentPreferences") = ""
Response.Cookies("ConsentMarketing") = ""

Response.Redirect "/easyUsers/CookiesPolicy.asp"
%>