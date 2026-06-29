<!--#include virtual="/easyAdmin/ASPheader.asp"--> 
<!--#include virtual="/easyStore/setup/CnfStore.asp"--> 
<!--#include virtual="/easyAdmin/class/aspJSON.asp"-->
<%
'If TipoUtente<100 Then 
On error resume next


Dim SchedaID, ProdottoID, ProdCartellaID, CartellaID
Dim NomeRiga, ProdMisure, MisureVal
Dim MostraPrezzo
Dim prezzo, sconto
Dim ProdPrezzo, ProdSconto,ProdNonScontabile
Dim ProdListino1, ProdListino2, ProdListino3
Dim ProdListino1Sconto, ProdListino2Sconto, ProdListino3Sconto
Dim ProdIva, TotaleIva, TotaleIvato
Dim ProdDisponibilitaSel
Dim ProdMinOrd, ProdMaxOrd, ProdUM
Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
Dim PrezzoVisibile, PrezzoVisibileRiga, ShoppingCart, ShoppingCartRiga
Dim MsgProdDisp
Dim arrColori, totColori, color_i
Dim CartellaNome, ColoreNome, ColoreStr
Dim ColoreImg, ColorLinkStart, ColorLinkStop
Dim MostraRigheProd	
Dim SQL, rs 
Dim oJSON, jsonstring

jsonstring = request.querystring
If Instr(jsonstring,"json")>0 Then 
	
 If INSTR(jsonstring,"&_=")>0 Then
   posiz = INSTR(jsonstring,"&_=")-1
   'Response.Write(posiz & "<br>")
   jsonstring = left(jsonstring,posiz)
   'Response.Write(jsonstring)
   'Response.End
  End If

  Set oJSON = New aspJSON
  oJSON.loadJSON(jsonstring)
  SchedaID = FixNumInt(oJSON.data("SchedaID"),0)		
  ProdottoID = FixNumInt(oJSON.data("ProdottoID"),0)	
  Set oJSON = Nothing
Else
	SchedaID = FixNumInt(Request("SchedaID"),0)
	ProdottoID = FixNumInt(Request("ProdottoID"),0)
End If


'''*** Limitazioni visibilità/ecommerce
ShoppingCart = False	
'	If TipoUtente>=eSUtentePrezzoVedi AND (TipoUtente>=eSUtenteSchedeRis OR SchedaRiservato="0") Then
PrezzoVisibile = True			
'	Else
'		PrezzoVisibile = False	
'	End If
If ProdPrezzoVedi = False Then PrezzoVisibile=False		'sospensione prezzi da configurazione
If modCommerce=True AND CommerceStop=False AND TipoUtente>=eSUtenteCart AND PrezzoVisibile=True Then
ShoppingCart = True	
End If
'** Test Aldersoft
If modCommerce=True AND TipoUtente=100 AND PrezzoVisibile=True Then ShoppingCart=True	


'''***seleziona righe prodotto da mostrare
SQL = "SELECT CatProdotti.ProdottoID, CatProdotti.ProdCod, CatProdotti.ProdNome"& LangArea & ", CatProdotti.ProdPrezzo, CatProdotti.ProdSconto, CatProdotti.ProdIva, ProdDisponibilita, CatProdotti.ProdMinord, CatProdotti.ProdMaxOrd, CatProdotti.ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione, CatProdotti.ProdUM, CatProdotti.ProdColoriCartellaID"
SQL = SQL & ", CatProdotti.ProdListino1, CatProdotti.ProdSconto1, CatProdotti.ProdListino2, CatProdotti.ProdSconto2, CatProdotti.ProdListino3, CatProdotti.ProdSconto3"
'If opzMisure=True Then
'SQL = SQL & ", CatProdotti.ProdMisure, CatMisure.MisNome_"& l(Lang) &", CatMisure.MisUnita, CatMisure.MisNPar, CatMisure.MisTipo"
'End If
If ProdFototExtra=True Then
SQL = SQL & ", FotoExtra.FotoM, FotoExtra.Foto, FotoExtra.FotoZoom"
End If
If lang<>LangPred Then
SQL = SQL & ", ProdNome"& LangAreaPred
End If
'If lang<>LangPred AND opzMisure=True Then
'SQL = SQL  &", CatMisure.MisNome_"& l(LangPred) &", CatMisure.MisUnita"'& LangAreaPred
'End If
'SQL = SQL & " FROM ((CatMisure RIGHT JOIN CatSchede ON CatMisure.MisureID = CatSchede.MisureID) LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID)"
SQL = SQL & " FROM CatProdotti "
If ProdFototExtra=True Then
SQL = SQL & "  LEFT JOIN FotoExtra ON CatProdotti.FotoExtraID = FotoExtra.FotoExtraID"
End If
SQL = SQL & " WHERE CatProdotti.SchedaID= "& SchedaID 
SQL = SQL & " AND ProdVisibile=" & strTrue
SQL = SQL & " ORDER BY ProdList, ProdNome" & LangArea
'Response.Write(SQL)
'Response.End
ConnectionApri()
Set rs = Server.CreateObject("ADODB.Recordset")
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly 
	
If Not rs.EOF Then 
%>
<div id="griglia-colori">
<%             
Do While not rs.EOF  
	ProdottoID = rs("ProdottoID")
	NomeRiga = rs("ProdNome" & LangArea)
	If lang<>LangPred AND (NomeRiga="" OR IsNull(NomeRiga)) Then
		NomeRiga = rs("ProdNome" & LangAreaPred)
	End If
	If NomeRiga="" OR IsNull(NomeRiga) Then
		NomeRiga = SchNome
	End If         

	ProdGiacenza = rs("ProdGiacenza")
	ProdGiacenzaVerifica = rs("ProdGiacenzaVerifica")
	ProdFuoriProduzione = rs("ProdFuoriProduzione")
	ProdMinOrd = rs("ProdMinord")
	If IsNull(ProdMinOrd) OR ProdMinOrd="" OR ProdMinOrd=0 Then
		ProdMinOrd=1
	End If		
	ProdMaxOrd = rs("ProdMaxOrd")
	ProdCartellaID = FixNumInt(rs("ProdColoriCartellaID"),0)
	'''*** visibilità prezzi e carrello
	ProdPrezzo = rs("ProdPrezzo")
	ProdSconto = rs("ProdSconto")
	ProdIva = rs("ProdIva")
	ProdListino1 = rs("ProdListino1")
	ProdListino2 = rs("ProdListino2")
	ProdListino1Sconto = rs("ProdSconto1")
	ProdListino2Sconto = rs("ProdSconto2")
	ProdDisponibilitaSel = rs("ProdDisponibilita")
	
	ShoppingCartRiga = ShoppingCart		' carrello attivo in base a impostaz. generale
	PrezzoVisibileRiga = PrezzoVisibile	' visibilità prezzo riga in base a impostaz. generale
	MostraPrezzoProdotto()
	If prezzo>0 AND PrezzoVisibileRiga=True Then	
		If ShoppingCart=True Then ShoppingCartRiga = True 'solo se condizione generale è True
	Else
		ShoppingCartRiga = False
		PrezzoVisibileRiga = False
	End If
	
	If opzProdGiacenza=True Then		
		If ProdGiacenza>0 OR ProdGiacenzaVerifica="0" Then
			MsgProdDisp = ""
		Else
			ShoppingCartRiga = False
			If ProdFuoriProduzione="1" Then
				MsgProdDisp = "<span class=""text-muted""><strong>"& etiEsaurito &"</strong></span>"
			Else
				MsgProdDisp = "<span class=""text-muted""><strong>"& etiRiassortimento &"</strong></span>"
			End If	'ProdFuoriProduzione
		End If 	'opzProdGiacenza
	End If
'****** CARTELLA - inizio
%>
<h3><%= NomeRiga %></h3>
<div class="row flex-container">
<% 
CreaCartellaColori(ProdCartellaID)
For color_i=0 to TotColori
  ColoreNome = Trim(arrColori(0,color_i))
  ColoreImg = Trim(arrColori(1,color_i))
  CreaIcoColore()
%>
  <div class="col-xl-5col col-md-5col col-sm-3 col-xs-2">
    <div class="box boxcolore">
      <form name="shop<%= ProdottoID %>_<%= ColoreNome %>" method="post" action="/easyCommerce/CartAgg.asp">
        <div class="boxico"><%= ColoreImg %></div>
        <div class="boxcontent text-center"> <%= ColoreNome %>
          <div class="prezzo text-center"><%= euro(Prezzo) %> &#8364;
            <% If ListinoBase<>Prezzo Then %>
            <span class="barrato"><%= etiPrezzoListino %> &#8364; <%= Euro(ListinoBase) %></span>
            <% End If %>
          </div>
          <!--prezzo-->
          <div class="text-center">
            <% If ProdMinord>1 OR ProdMaxOrd>0 Then %>
            <select name="qta" >
              <% For i=ProdMinord to ProdMaxOrd %>
              <option value="<%= i %>"><%= i %></option>
              <% Next %>
            </select>
            <% Else %>
            <span>Q.tà</span>
            <input class="form-control shop-quantita" name="qta" size="6" type="text" value="<%= ProdMinord %>" >
            <% End If %>
            &nbsp;<%= ProdUM %>
            <input name="SchedaID" type="hidden" value="<%= SchedaID %>">
            <input name="ProdottoID" type="hidden" value="<%= ProdottoID %>">
            <input name="RigaNote" type="hidden" value="<%= ColoreNome %>">
            <button class="btn btn-sm btn-success" title="<%= BtnAddCart %>" data-bs-toggle="tooltip" type="submit"><span class="fas fa-shopping-cart"></span></button>
            &nbsp;&nbsp;
            <button  title="<%= etiAggiungiLista %>" data-bs-toggle="tooltip" type="button" class="btn  btn-sm btn-light" onClick="CartToDesideri(<%= ProdottoID %>)" ><span class="fas fa-heart"></span></button>
          </div>
        </div>
      </form>
    </div>
    <!--//box--></div>
  <!--//col-->
<% Next %>
</div>
<!-- //row--> <hr>
<%  	'****** CARTELLA - fine               
		rs.MoveNext
	  Loop	
	  
End If 'rs.EOF
rs.Close
Set rs = Nothing 

ConnectionChiudi()

If err Then Response.Write err.description
%>
