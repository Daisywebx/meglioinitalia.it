<%
'***REV. 1.1 Silvia + Mauro 2022/01/11

'************************* CONFIGURA - inizio ***********************************
Const AttivaCookieConsent = "alder"       		'"alder"  "iubenda"
Const CookieConsentMarketing = False			'attivare se è attivo Pixel di Facebook o Google TagManager
Const CookieConsentGeo = False
'Const cnfGoogleAnalytics = ""

Dim CookieConsentPolicyLink
CookieConsentPolicyLink = "/easyUsers/CookiesPolicy.asp"

'**** SE variabile non definita: CreaLinkPrivacy; attiva righe sottostanti
'Function CreaLinkPrivacy(0)
'	Dim urlPrivacy
'	If pagPrivacy>0 Then
'	  urlPrivacy = "/easyPages/Page.asp?pageid="& pagPrivacy
'	Else
'	  urlPrivacy = "/easyUsers/PrivacyPolicy.asp" 
'	End If
'	CreaLinkPrivacy = urlPrivacy
'End Function

'***** SOLO PER IUBENDA
'**** Se IubendaCod genera errore: variabile non definita: attiva righe sottostanti
'Dim IubendaCod
'IubendaCod = ""

'************************* CONFIGURA - fine ***********************************
Function LeggiIubendaCookies()
    ' purpose-1 = necessari (recaptcha)' purpose-2 = interazioni (chat)' purpose-3 = miglioramento (social) ' purpose-4 = misurazione ' purpose-5 = pubblicita
    '{"timestamp":"2022-01-05T09:36:13.398Z","version":"1.35.3","purposes":{"1":true,"2":true,"3":true,"4":true,"5":true},"id":775731,"cons":{"rand":"1c78ab"}}
    '_iub_cs-775731
    Dim iubendacookie, iubpurposes
    Dim oJSON, jsonstring, purpose, this
	Dim granular, euconsent
	
    iubendacookie = Request.cookies("_iub_cs-" & IubendaCod)
	granular = Request.cookies("_iub_cs-" & IubendaCod & "-granular")
	euconsent = Request.cookies("euconsent-v2")

    jsonstring = iubendacookie
    If jsonstring<>"" AND Not IsNull(jsonstring) Then 
        Set oJSON = New aspJSON
        oJSON.loadJSON(jsonstring)

        'Response.Write oJSON.data("timestamp") & "<br>"
        Set this = oJSON.data("purposes")

        If this.item("2") = "True" Then 
			Response.Cookies("ConsentBasics") = "true"
		Else
			Response.Cookies("ConsentBasics") = ""
		End If
        If this.item("3") = "True" Then 
			Response.Cookies("ConsentPreferences")  = "true"
		Else
			Response.Cookies("ConsentPreferences")  = ""
		End If
        If this.item("4") = "True" Then 
			Response.Cookies("ConsentStatistics") = "true"
		Else
			Response.Cookies("ConsentStatistics") = ""
		End If
        If this.item("5") = "True" Then 
			Response.Cookies("ConsentMarketing") = "true"
		Else
			Response.Cookies("ConsentMarketing") = ""
		End If
        'For Each purpose In oJSON.data("purposes")
        '    Response.Write purpose & ":"  &  this.item(purpose) & "<br>"
        'Next
        Set oJSON = Nothing
    ENd If
	If granular<>"" AND euconsent<>"" Then Response.Cookies("ConsentMarketing") = "true"
END Function

Function CookieConsentPopup()
    Dim msgNecessary, msgPreferences, msgStatistics, msgMarketing, msgConsentGeolocalization
    Dim msgCookiePopup
    Dim btnAccetta, btnRifiuta, btnConfigura, btnSalva
    Dim urlPrivacy

    'urlPrivacy = CreaLinkPrivacy()
    '****ATTENZIONE AGLI APOSTROFI!!!!
    '**** vanno scritti così: \'
    If lang=1 Then
        btnAccetta = "Accetta tutti"
		btnRifiuta = "Solo necessari"
        btnConfigura = "Personalizza"
        btnSalva = "Salva preferenze"
		msgCookiePopup = "Questo sito utilizza cookies tecnici e cookie di terze parti. Puoi liberamente prestare o revocare il tuo consenso per i cookie opzionali in qualsiasi momento. Chiudendo questa informativa continui accettando solo i cookies necessari all\'erogazione dei servizi del sito.<br> Vedi <a href="""& CookieConsentPolicyLink &""">Cookie Policy completa</a>"
        
        msgNecessary = "<strong>Cookie tecnici</strong><br> indispensabili per l\'erogazione dei servizi previsti dal sito. <span class=""evidword"">Il sito web non può funzionare correttamente senza questi cookie.</span>"

        msgPreferences = "<strong>Cookie per interazioni e servizi</strong><br>permettono di accedere a risorse e contenuti esterni (condivisioni sui social network, mappe interattive, video o live chat etc.). Possono impostare cookie di terze parti. "
        msgStatistics = "<strong>Cookie statistici</strong><br>aiutano a capire come gli utenti interagiscono con il sito raccogliendo informazioni in forma anonima."
        msgMarketing = "<strong>Cookie per il marketing</strong><br>monitorano le scelte degli utenti in risposta a determinate campagne promozionali."
        msgConsentGeolocalization = "<strong>Cookie di geolocalizzazione</strong><br>servono ad erogare specifiche informazioni legate alle mappe"
    Else
        btnAccetta = "Allow all"
		btnRifiuta = "Only neccessary"
        btnConfigura = "Customize"
        btnSalva = "Allow selection"
		msgCookiePopup =  "This website uses Cookies to provide a better experience. We use them to analyze how our sites are used and connect to social networking sites. You have the right to choose whether or not to accept Cookies. <br>For more information, please see our <a href="""& urlPrivacy &""">Privacy Policy</a>. Closing this information, you continue accepting only necessary cookie categories."
        
        msgNecessary = "Necessary cookies help make a website usable by enabling basic functions like page navigation and access to secure areas of the website. The website cannot function properly without these cookies."
        msgPreferences = "Cookies for interactions and services allow you to access external resources and contents, such as social, interactive maps, videos or live chat. They can be provided by third parties and set external cookies."
        msgStatistics = "Statistic cookies help website owners to understand how visitors interact with websites by collecting and reporting information anonymously."
        msgMarketing = "Marketing cookies are used to track visitors across websites. The intention is to display ads that are relevant and engaging for the individual user and thereby more valuable for publishers and third party advertisers."
        msgConsentGeolocalization = "Allow access to geolocation data"
  End If
%>
<script src="/js/CookieConsent/popupConsent.js"></script> 
<script>
var cookieConsentOptions = {
	textPopup: '<%= msgCookiePopup %>',
	textButtonAccept : '<%= btnAccetta %>',
	textButtonReject : '<%= btnRifiuta %>',
	textButtonConfigure : '<%= btnConfigura %>',
	textButtonSave : '<%= btnSalva %>',
	authorization: [
		{
		  textAuthorization: '<%= msgNecessary %>',
		  nameCookieAuthorization: 'cookieConsent'
		},
		{
		  textAuthorization: '<%= msgPreferences %>',
		  nameCookieAuthorization: 'ConsentPreferences'
		}
		<% If cnfGoogleAnalytics<>"" AND cnfGoogleAnalytics<>"0" Then %>
		,
		{
			textAuthorization: '<%= msgStatistics %>',
			nameCookieAuthorization: 'ConsentStatistics'
		}
		<% End If %>
		<%  If CookieConsentMarketing = True Then %>
		,
		{
			textAuthorization: '<%= msgMarketing %>',
			nameCookieAuthorization: 'ConsentMarketing'
		}
		<%  End If %>

		<% If CookieConsentGeo = True Then 'cnfGoogleMapKey<>"" AND  %>
		,
		{
			textAuthorization: '<%= msgConsentGeolocalization %>',
			nameCookieAuthorization: 'ConsentGeolocalization'
		}
		<% End If %>

	]
}
popupConsent(cookieConsentOptions);
</script>
<%
End Function


Dim ConsentBasics, ConsentPreferences, ConsentStatistics, ConsentMarketing, ConsentGeolocalization
'***** IUBENDA
If AttivaCookieConsent = "iubenda" Then LeggiIubendaCookies()

If AttivaCookieConsent = "alder" Then 
	Response.Cookies("ConsentBasics") = "true"
End If
ConsentBasics = Request.Cookies("ConsentBasics")
ConsentPreferences = Request.Cookies("ConsentPreferences") 
ConsentStatistics = Request.Cookies("ConsentStatistics")     
ConsentMarketing = Request.Cookies("ConsentMarketing")
ConsentGeolocalization = Request.Cookies("ConsentGeolocalization")


' '*** opzioni Aldersoft
' ConsentBasics= "true"	'Response.Cookies("ConsentBasics")  - Recaptcha, GoogleFonts
' ConsentPreferences = "true"	'Response.Cookies("ConsentPreferences") - Social, Maps
' ConsentStatistics = "true"	'Response.Cookies("ConsentStatistics")     - Analytics
' ConsentMarketing = "true"	'Response.Cookies("ConsentMarketing")
' ConsentGeolocalization = "true"	'Response.Cookies("ConsentGeolocalization")


'https://www.tagmanageritalia.it/guida-gdpr-disabilitare-cookie-youtube-e-google-maps/#gref
%>
