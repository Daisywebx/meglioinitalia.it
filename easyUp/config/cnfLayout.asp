<%
'***HEADER
Const cnfHeaderSticky = True
Const HeaderLogo = "LogoTop.png"
Const HeaderLogoStampa = "LogoTop.png"
Const HeaderLogoMail = "LogoTop.png"
Const cnfTitolohover = False
Const cnfIcoFreccia = "chevron-circle"


Dim SliderAttivo, ShadowboxAttivo, JcarouselAttivo, SupersizedAttivo, LazyAttivo, cnfTickerLib
SliderAttivo = False
LazyAttivo = False
ShadowboxAttivo = True
JcarouselAttivo = True
cnfTickerLib = False
SupersizedAttivo = False


'***LAYOUT
Dim cnfStileGriglia
Dim MostraTitoloPagina
Dim MenuDxSize, MenuSxSize, ContSize
cnfStileGriglia = "container"
MostraTitoloPagina = True
ContSize = 9
MenuSxSize = 3
MenuDxSize = 0
'***Versione menu
Const cnfVersioneMenu = 1
Const cnfMenuVerticale = "minimo"


'***Generali
Const MaxZoomW = 1920
Const MaxZoomH = 1080
Const CatIcoW = 720
Const CatIcoH = 480
Const BoxIcoW = 480
Const BoxIcoH = 360
Const BoxIcoSquareW = 480
Const BoxIcoSquareH = 480
Const BoxIcoRectW  = 480
Const BoxIcoRectH  = 270
Const BoxIcoVarW  = 100
Const BoxIcoVarH  = 75
Const BoxIcoThumbW  = 80
Const BoxIcoThumbH  = 80
Const BgIco = "ffffff"
Const cnfTransparentColor = "ffffff"
Const cnfTransparentDisable = True
Const CropImmagine = 0
Const CropIco = 0
Const FixedImg = 1
Const FixedIco = 4
Const MaxImgSize = 10485760
Const MaxFileSize = 10485760


'***LAYOUT Slider
Const SliderFullPageW  = 1920
Const SliderFullPageH  = 1080
Const SliderFullTopW  = 1920
Const SliderFullTopH  = 400
Const SliderBoxedW  = 1200
Const SliderBoxedH  = 600
Const SliderSbPageW  = 990
Const SliderSbPageH  = 560
Const SliderCst1W  = 600
Const SliderCst1H  = 600
Const SliderCst2W  = 0
Const SliderCst2H  = 0
'***Watermark
Const cnfNewsAttivaWatermark = False
Const cnfStoreAttivaWatermark = False
Dim WtmImage, Wtm_width, Wtm_height
Dim WtmImage_zoom, Wtm_width_zoom, Wtm_height_zoom
Dim WtmImage_ico, Wtm_width_ico, Wtm_height_ico
WtmImage = "/pagine/sfondi/watermark.png"
Wtm_width = 450
Wtm_height = 220
WtmImage_zoom = "/pagine/sfondi/watermark.png"
Wtm_width_zoom = 450
Wtm_height_zoom = 220
WtmImage_ico = "0"
Wtm_width_ico = 0
Wtm_height_ico = 0
'***LAYOUT Modulo Pages
Const DoubleView = False
Const NewsIndex = "col-md-3"
Const NewsPaging = 30
Const NewsIndexMenuSx = True
Const NewsIndexMenuDx = False
Const cnfIconews = "Ico"
Const BoxMaxEvid1 = 1
Const BoxEtiEvid1 =  "Notizie" 
Const BoxRndEvid1= False
Const BoxMaxEvid2 = 4
Const BoxEtiEvid2 =  "In evidenza" 
Const BoxRndEvid2= False
Const BoxMaxEvid3 = 0
Const BoxEtiEvid3 = "" 
Const BoxRndEvid3= False
Const IcoNewsEvid1 = "Ico"
Const IcoNewsEvid2 = "Ico"
Const IcoNewsEvid3 = "Ico"
Const NewsSliderFotoMax = 50
Const NewsSliderGruppiMax = 2
Const PageGalleryPred = 2
Const opzNewsAttivaCarouselMin = 6
Const NewsSlideZoom = 1
Const cnfStoreSwapIco= True
Const opzNewsSliderEti1 = "Pagina"
Const opzNewsSliderEti2 = "Testata"
Const opzNewsSliderEti3 = "Gruppo3"
Const opzNewsSliderEti4 = "Gruppo4"
Const opzNewsSliderSize1 = "SBPage"
Const opzNewsSliderSize2 = "FullTop"
Const opzNewsSliderSize3 = ""
Const opzNewsSliderSize4 = ""
Const opzNewsIcoSize1 = "IcoRect"
Const opzNewsIcoSize2 = "Ico"
Const opzNewsIcoSize3 = "Ico"
Const opzNewsIcoSize4 = "Ico"


'***LAYOUT Modulo Store
Const DoubleViewStore = True
Const CatalogoIndex = "col-md-4 col-sm-6"
Const MostraIndiceCategorie = True
Const StorePaging = 12
Const cnfIcoStore = "IcoSquare"
Const StoreIndexMenuSx = True
Const StoreIndexMenuDx = False
Const StoreSchedaMenuSx = False
Const StoreSchedaMenuDx = False
Dim AttivaDescrBreve
AttivaDescrBreve = False


Const opzStoreSliderEti1 = "Foto Scheda"
Const opzStoreSliderEti2 = "Testata"
Const opzStoreSliderEti3 = "Colori"
Const opzStoreSliderEti4 = "Foto 3D"
Const opzStoreSliderEti5 = "Gruppo5"
Const opzStoreSliderSize1 = "Cst1"
Const opzStoreSliderSize2 = "FullTop"
Const opzStoreSliderSize3 = "Cst1"
Const opzStoreSliderSize4 = "Cst1"
Const opzStoreSliderSize5 = ""
Const opzStoreIcoSize1 = "IcoSquare"
Const opzStoreIcoSize2 = "IcoRect"
Const opzStoreIcoSize3 = "IcoSquare"
Const opzStoreIcoSize4 = "IcoSquare"
Const opzStoreIcoSize5 = "Ico"


Const StoreSlideFotoMax = 20
Const StoreSlideGruppiMax = 4
Const SlideZoom = 1
Const StoreSlidePred = 2
Const opzStoreAttivaCarouselMin = 6
Const Evid1Max = 3
Const Evid2Max = 3
Const Evid3Max = 4
Const IcoStoreEvid1 = "IcoSquare"
Const IcoStoreEvid2 = "IcoSquare"
Const IcoStoreEvid3 = "IcoSquare"
Const IcoStoreEvid4 = "Ico"
Const BoxStoreEvid1 = "Novit&agrave;"
Const BoxStoreEvid2 = "Promo"
Const BoxStoreEvid3 = "Outlet"
Const cnfStoreSlideMax = 0
Const etiStoreSlide = "-"


Const CnfFotoBannerTot = 30
Const BannerPred = 15
Const CnfBannerTit = True
Const CnfBannerSubTit = True
Const CnfBannerDescr = True
Const CnfFotoBannerClassSpecial = True
Const CnfFotoBannerMultilingua = False
Const eBImgPerc = "/easyUp/eBanner/"
Const eBOriginalPerc = "/easyUp/eBanner/orig/"
Dim CnfBannerLink
Dim eBSlideClass1, eBSlideClass2, eBSlideClass3
Dim eBSlideStile1, eBSlideStile2, eBSlideStile3, eBSlideStile4, eBSlideStile5
CnfBannerLink = True
eBSlideClass1 = "ms-stile1"
eBSlideClass2 = "ms-stile2"
eBSlideClass3 = "ms-stile3"


eBSlideStile1 = "tema 1"
eBSlideStile2 = "tema 2"
eBSlideStile3 = "tema 3"
 %>