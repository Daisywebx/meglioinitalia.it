<%
'*** Parametri base
Const CDSN = "meglioinitalia.it"
Const Cdominio = "meglioinitalia"
Const BaseDatiSito = "MySql"
Const ServerSito = "Plesk"
Const AccessoDB = "mitalia"
Const Ccontratto = 1140
Const st_ragsoc = "MeglioinItalia by Aldersoft sas"
Const st_piva = "01347950998"
Const st_codfisc = "01347950998"
Const st_felettronica = "<strong>X2PH38J</strong>"
Const st_rea = ""
Const st_capitalesociale = ""
Const st_indirizzo = "Via Armando Pica 11 - 16133 Genova (GE)"
Const st_telfax = "010 3732423"
Const st_telfax2 = "010 394503"
Const st_telfax3 = "010 391493"
Const st_telfax4 = ""
Const respnome = "R. Ontano"
Const CLogout = "/index.asp"
Const AdminMail = "info@aldersoft.com"
Const AdminMailRiservato = False
Const cnfMailPEC = ""
Const cnfEmailContatti = "info@aldersoft.com"
Const cnfEmailCommerce = "info@aldersoft.com"
Const cnfEmailFirma = "Aldersoft Web Design"
Const UserPage = "/easyUsers/UtentePdc.asp"


'*** Responsive
Const cnfAttivaResponsive = 1
'*** Moduli attivi
Const ModNews = True
Const NewsMaxPage = 1000
Const cnfNewsCategorie = True
Const cnfNewsCategorieLivMax = 1
Const cnfNewsCategorieMax = 3
Const cnfNewsCategorieLiv1Attivo = True
Const opzNewsAllegati = 30
Const OpzNewsRss = False
Const OpzNewsCorrelate = True
Const OpzNewsCorrelateKeywords = False
Const OpzSchedeCorrelatexNews = False
Const opzNewsCalendario = True
Const opzNewsFiltraXData = True
Const opzNewsCommenti = False
Const opzNewsCommentiVoto = False
Const opzNewsVarianti = False
Const opzNewsMultimedia = True
'***'*** STORE
Const ModStore = True
Const cnfStoreTipo = 0
Const StoreMaxProd = 1000
Const opzAllegati = 10
Const cnfStoreCategorieLivMax = 2
Const cnfStoreCategorieMulti = False
Const cnfStoreCategorieLiv1Attivo = True
Const cnfStoreCollezioni = False
Const cnfStoreStagioni = False
Const cnfStoreCategorieParamOpz = False
Const StoreOpzMappa = True
Const opzCercaAdv = False
Const SchMultiProd = True
Const cnfStoreFeedRss = False
Const opzVarianti = True
Const opzComposizione = True
Const opzMisure = True
Const opzTaglie = True
Const opzMagazzino = False
Const opzModelli = True
Const opzColore = 2
Const opzColoreTipo = 0
Const opzSchedeAccessori = False
Const opzSchedeCorrelate = True
Const opzPagineCorrelate = True
Const opzTabCustom = False
Const opzStoreCommenti = False
Const opzElencoSchedeMail = True
Const opzStoreCommentiVoto = False
Const opzPrezzoImponibile = False
Const opzMostraPrezzoIvato = True
Const opzEsenzioneImposte = False
Const AliquotaIVA1 = "22"
Const AliquotaIVA2 = "10"
Const AliquotaIVA3 = "5"
Const AliquotaIVA4 = "4"
'*** Listini
Const ProdListino1Utente = 999
Const ProdListino2Utente = 999
Const ProdListino3Utente = 999
Dim ListinoBaseEti, Listino1Eti, Listino2Eti, Listino3Eti
ListinoBaseEti = "Prezzo"
Listino1Eti = ""
Listino2Eti = ""
Listino3Eti = ""
'***  bolcommerce
Const ModCommerce = False
Const cnfTipoCommerce = 2
Const SpedCostiIDNegozio = 2
Const opzEasyOrder = False
Const opzCommerceSpedizione = False
Const opzConsegnaLocale = False
Const opzCommerceZoneSped = False
Const opzCommerceValuta = False
Const opzCommerceNoRegistraz = False
Dim opzOrdineMinimo, opzOrdineMassimo, MinSpedGratuita
opzOrdineMinimo = 30
opzOrdineMassimo = 0
MinSpedGratuita = 100
Const MaxSpedContrassegno = 999
Const opzListaAcquisti = False
Const opzCodiciSconto = False
Const ScontoPrimaIscriz = 0
Const opzOperatoreAcquisto = False
Const opzFattura = False
Const opzRegalo = False
Const opzRegaloFirma = False
Const opzSeeCartSummary = False
Const opzProdGiacenza = True
Const opzProdDisponibilita = True
Const opzProdSpecificaPeso = 2
Const opzProdOrdineMin = False
Const opzProdOrdineMax = False
Const opzProdTipoTrasporto = False
Const SchDataVedi = False
Const ListinoOffertaTemp = ""
Const ProdDataVedi = False
Const ProdDataFiltra = False
Const opzTracking = False
Const opzCostiSpedAccessori = False
Const OrdineIDManuale = False
Const MostraProgressBar = False
'*** GALLERY
Const ModGallery = False
Const eGMaxFoto = 1000
Const cnfGalleryCategorieLivMax = 3
Const cnfGalleryCategorieMulti = False
Const cnfGalleryCategorieLiv1Attivo = True
Const GalleryOpzMappa = True
Const opzeGVarianti = False
Const opzGalleryCommenti = False
Const opzGalleryCommentiVoto = False
'*** EVENTS
Const ModEvents = False
Const MenuEventiData = False
Const EvAllegati = 10
Const MenuEventiIco = False
Const cnfEventsCategorieLivMax = 1
Const cnfEventsCategorieMulti = False
Const cnfEventsCategorieLiv1Attivo = True
Const opzevVarianti = False
Const cnfEvFeedRss = False
Const cnfEvIscrizioni = False
Const cnfEvFotoExtra = True
Const cnfEvSlideAnimato = True
Const EventiOpzMappa = True
Const opzEventsCommenti = False
Const opzEventsCommentiVoto = False
'*** PORTALE
Const ModPortale = True
Const cnfPortalCategorieLivMax = 3
Const cnfPortalCategorieMulti = False
Const cnfPortalCategorieLiv1Attivo = True
Const cnfPortalNewsMax = 10
Const cnfPortalStoreMax = 10
Const cnfPortalGalleryMax = 10
Const cnfPortalMapMax = 10
'*** MAPPE
Const ModMap = True
Const cnfMapScripting = 1
Const cnfMapCategorieLivMax = 0
Const cnfMapCategorieLiv1Attivo = False
Const cnfMapModuli = True
Dim opzMapAree, opzMapPercorsi, opzMappaPuntixTipo, opzbolMappaSearch
opzMapAree = False
opzMapPercorsi = False
OpzMappaPuntixTipo = True
opzbolMappaSearch = True
'*** USERS
Const ModUsers = True
Const ModUsersDownload = False
Const ModUsersPub = False
Const opzUserWarranty = False
Const ModMaillist = True
Const ModNewsletter = True
Const ModAreaRiservata = True
Const opzUsersOpenRegistraz = False
Const opzConfermaUtente = False
Const OpzLogin = "login"
Const opzPuntoMappaUsers = False
Const opzUsersVarianti = False
Const ModCRM = True
Const ModGoogle = True
Const ModURLRewrite = False
Const ModHttpsAttivo = False
Const tokenSEO = "D0hLBRfmVqrDqOPUv1hJskI0J5dJbejbtaKDHJodWTVorjeU2ka24fzP04d1o5wU"
Const opzBanner = True
Const opzSliderHomeAdmin = True
Const opzSliderPagineAdmin = True
Const ModMagazine = False
Const cnfMagazineCategorieLivMax = 2
Const cnfMagazineCategorieLiv1Attivo = False


'***Permessi Utenti
Const Redazione = 50
Const UtenteMinMotori = 90
Const UtenteMinUsers = 50
Const UtenteMinNews = 50
Const eNUtenteRis = 0
Const TipoUtenteNews = 999
Const TipoUtenteEventi = 999
Const TipoUtenteInserzioni = 999
Const eSUtentePrezzoVedi = 0
Const eSUtentePrezzoScorporato = 999
Const eSUtenteCart = 1
Const eSUtenteSchedeRis = 0


'***Social
Const AttivaIconeSocial = True
Const ModNoticeBoard = False
Const AttivaPopUpCookies = True


'***Lingue attive
Const lang1 = True
Const lang2 = True
Const lang3 = False
Const lang4 = False
Const lang5 = False
Const lang6 = False
Const ModLingue = 2
Const ModMultiLingua = True
Const LangPred = 1
Const publang1 = True
Const publang2 = True
Const publang3 = False
Const publang4 = False
Const publang5 = False
Const publang6 = False
Const LangAreaPred = "_it"
Const ChooseLangStyle = "select"
Const cnfMostraCambioLingue = False


'***Servizi esterni
Const cnfGoogleAnalytics = "G-KX084VV4HK"
Const cnfGA_advanced = True
Const cnfGoogleTagManager = ""
Const cnfGoogleMapKey = "AIzaSyB7titxJNOZQwiPGgFFmncoVEeQTBN8RLk"
Const cnfPayPalMerchant = ""
Const recaptcha_public_key = "6Ldy05ggAAAAAAcmzHl6Lb_hG6adUij0ezbDlwJu"
Const recaptcha_private_key = "6Ldy05ggAAAAAGlB6l3RPGHjXWlYkOQvT1DXyJrm"
Const st_twitter = "@aldersoft_info"
Const st_youtube = "https://www.youtube.com/user/aldersoft"
Const st_linkedin = ""
Const st_FBpage = "https://www.facebook.com/aldersoft"
Const st_FBappID = "1506814042943104"
Const st_instagram = ""
Const st_Whatsapp = ""
Const iubenda_1 = ""
Const iubenda_2 = ""
Const iubenda_3 = ""
Const iubenda_4 = ""
Const iubenda_5 = ""
Const iubenda_6 = ""
Const opzCookieConsent = "0"
'***Pagine di Servizio
Const pagNewsHome = 1
Const pagMappa = 4
Const pagIndirizzi = 0
Const pagContatti = 2
Const SettoreNewsVedi = True
Const SettoreAttachVedi = False
Const pagPopUp = 3
Const PopUpHomeVedi = False
Const pagRegNewsletter = 23
Const pagRegistrazione = 28
Const pagCommenti = 0
Const pagPrivacy = 0
Const pagCatalogo = 0
Const pagCondizVendita = 0
Const pagSpeseSped = 0
Const pagPaginaRecesso = 0
Const pagModuloReso = 0
Const pagEvents = 0
Const pagPortaleRegolamento = 0


 %>