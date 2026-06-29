<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
Dim SchCod
Dim SchedaID, ProdottoID
Dim PortaleID
Dim VarNome, VarDescr, VarTesto
Dim VarPageID, ComposizioneID
Dim arrVariantiSel, strVarianti				'ricerca per varianti multiple
Dim evid1, evid2, evid3, special
'*** Settori / Categorie
Dim arrRecord, TotRecord
Dim arrCategoriaSel, strCategoria, CategoriaCODsel		'ricerca per categoria multipla
Dim CategoriaTitle, CategoriaDescr
Dim SettorePageID, CatPageID, SubCatPageID, TestoNews
Dim FirstIco, FirstIco2
Dim MostraIcoCategorie
Dim selectSQL, JoinSQL, SQL, rs
Dim cong, concat
Dim ordina, arrOrdinaSql
Dim OrdinaSQL
Dim strlink
Dim Paramback
Dim TotSchede
Dim pg, PgTot
Dim i, y, itemID
'*** Ricerca
Dim Nomecampo							'campo concatenato per la ricerca
'*** Ricerca Avanzata
Dim SchNome, SchDescr, SchColore
Dim ParamOpz
Dim SchTxt1, SchTxt2, SchTxt3, SchNum1, SchNum2, SchNum3
Dim SchBool1, SchBool2, SchBool3
Dim strVani, strMq, strPrezzo
'Dim arrSelezione, id_selezione
Dim ModelloID, arrModelliSel, strModelli
Dim MisureID
Dim MostraPrezzo
'Dim arrRangePrezzo, RangePrezzo
Dim pb_step

bolCompraDaAnteprima = True
ModelloID = "0"
MinPrice = FixNumInt(Request("MinPrice"),0)
MaxPrice = FixNumInt(Request("MaxPrice"),100000000)
PageID = FixNumInt(Request.QueryString("PageID"),0)
pg = FixNumInt(Request( "pg" ),1)

SELECT CASE PageID
  Case 30
  	PortaleID = 49
	ZonaNome = ""
  Case Else
  	PortaleID = 0
END SELECT
PortaleID = 49
ZonaNome = ""
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
%>
<!--#include virtual="/easyUsers/menu/breadcrumbs_inc.asp"-->
<!--#include virtual="/easyPortal/menu/AccountProgressBar_inc.asp"-->
<!--#include virtual="/easyStore/StoreMostra_inc.asp"-->
<%
Set rs = Nothing
ConnectionChiudi()
%>