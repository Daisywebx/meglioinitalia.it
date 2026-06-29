<% 
SUB TabProdotti(nSchedaID)
  Dim arrMisureVal, arrMisureEti, arrMisureUnita, MisureTipo
  Dim NomeRiga, ProdMisure, MisureVal
  Dim ProdDisponibilitaSel
  Dim SQLprod, rsProd
  Dim ProdMinOrd, ProdMaxOrd, ProdUM
  Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
  Dim ProdTxt(3),ProdNum(3)
  Dim arrTaglie, TotTaglie, TotTaglieSelect, strSelectTaglie
  Dim IcoZoomSrc
  Dim PrezzoVisibile, PrezzoVisibileRiga, ShoppingCart, ShoppingCartRiga
  Dim MsgProdDisp
  Dim AzioneProdCart
  Dim ProdTipoTrasporto
  Dim MostraRigheProd	
  Dim MostraIntestazioneTab 			'intestazione di tabella (SchedaProd_inc.asp)
  Dim bolMostrFoto, bolMostraCod, bolMostraMisure, bolMostraColori, bolMostraPrezzo
  Dim trasportoTxt, trasportoStile
  Dim row
    
  '''*** Limitazioni visibilità/ecommerce
  MostraIntestazioneTab = False
  ShoppingCart = False	
  If TipoUtente>=eSUtentePrezzoVedi AND (TipoUtente>=eSUtenteSchedeRis OR SchRiservato="0") Then
    PrezzoVisibile = True			
  Else
    PrezzoVisibile = False	
  End If
  If ProdPrezzoVedi = False Then PrezzoVisibile=False		'sospensione prezzi da configurazione

  If modCommerce=True AND CommerceStop=False AND TipoUtente>=eSUtenteCart AND PrezzoVisibile=True Then
    ShoppingCart = True	
  End If

  '** Test Aldersoft
  If modCommerce=True AND TipoUtente=100 AND PrezzoVisibile=True Then ShoppingCart=True	

  '***Definisco righe prodotto da mostrare in base al conteggio già fatto in Catschede
  If SchRigheTot >0 Then	''SchRigheTot  è riempita in schedeVedi
    MostraRigheProd  = True
  Else
    MostraRigheProd  = False
  End If

  Set rsProd = Server.CreateObject("ADODB.Recordset")
  ''***Verifica righe/colonne prodotto da mostrare
  SQLprod = "SELECT `FotoExtraID`, `ProdCod`, ProdNome"& LangAreaPred &", ProdMisure, ProdPrezzo FROM `catprodotti` WHERE SchedaID=" & SchedaID
  rsProd.Open SQLprod, Connection, adOpenForwardOnly, adLockReadOnly 
  If not rsProd.Eof Then
    arrRecord = rsProd.GetRows()
    TotRecord = ubound(arrRecord, 2)
  Else
    TotRecord = -1
    MostraRigheProd  = False
  End If
  rsProd.Close

  '*** visibilità campi
  bolMostrFoto = False
  bolMostraCod = False
  bolMostraMisure = False
  bolMostraColori = False
  bolMostraPrezzo = False
  If TotRecord=-1 Then
    MostraRigheProd = False
  Else 
    For i=0 to TotRecord
      If arrRecord(1,i)<>"" OR arrRecord(2,i)<>"" Then MostraRigheProd = True
      If arrRecord(1,i)<>"" Then bolMostraCod = True
      If arrRecord(0,i)>0 Then bolMostrFoto = True
      If arrRecord(3,i)<>"" Then bolMostraMisure  = True
      If arrRecord(4,i)<>"" Then bolMostraPrezzo  = True
    Next
    If bolMostraPrezzo = False Then PrezzoVisibile = False
    If TotRecord=0 AND PrezzoVisibile = False Then MostraRigheProd = False
  End If


  If MostraRigheProd = True Then
  '''***seleziona righe prodotto da mostrare
  SQLprod = "SELECT CatProdotti.ProdottoID, CatProdotti.ProdCod, CatProdotti.ProdNome"& LangArea & ", CatProdotti.ProdPrezzo, CatProdotti.ProdSconto, CatProdotti.ProdIva, ProdDisponibilita, CatProdotti.ProdMinord, CatProdotti.ProdMaxOrd, CatProdotti.ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione, CatProdotti.ProdUM, CatProdotti.ProdColoriCartellaID"
  SQLprod = SQLprod & ", CatProdotti.ProdListino1, CatProdotti.ProdListino2, ProdListino3, CatProdotti.ProdSconto1, CatProdotti.ProdSconto2, CatProdotti.ProdSconto3"
  If ProdDataVedi=True Then
    SQLprod = SQLprod & ", ProdData1, ProdData2"
  End If
  If opzMisure=True Then
    SQLprod = SQLprod & ", CatProdotti.ProdMisure, CatMisure.MisNome_"& l(Lang) &", CatMisure.MisUnita, CatMisure.MisNPar, CatMisure.MisTipo"
  End If
  '''*** Info Extra
  SQLprod = SQLprod & ", CatProdotti.ProdMinord, CatProdotti.ProdNum1, CatProdotti.ProdNum2, CatProdotti.ProdNum3, CatProdotti.ProdTxt1, CatProdotti.ProdTxt2, CatProdotti.ProdTxt3, CatProdotti.ProdBool1, CatProdotti.ProdBool2, CatProdotti.ProdBool3, ProdTipoTrasporto"
  'If ProdFototExtra=True Then
    SQLprod = SQLprod & ", FotoExtra.FotoM, FotoExtra.Foto, FotoExtra.FotoZoom"
  'End If
  If lang<>LangPred Then
    SQLprod = SQLprod & ", ProdNome"& LangAreaPred
  End If
  If lang<>LangPred AND opzMisure=True Then
    SQLprod = SQLprod  &", CatMisure.MisNome_"& l(LangPred) &", CatMisure.MisUnita"'& LangAreaPred
  End If
  SQLprod = SQLprod & " FROM ((CatMisure RIGHT JOIN CatSchede ON CatMisure.MisureID = CatSchede.MisureID) LEFT JOIN CatProdotti ON CatSchede.SchedaID = CatProdotti.SchedaID)"
  If ProdFototExtra=True Then
    SQLprod = SQLprod & "  LEFT JOIN FotoExtra ON CatProdotti.FotoExtraID = FotoExtra.FotoExtraID"
  End If
  SQLprod = SQLprod & " WHERE CatProdotti.SchedaID= "& SchedaID 
  SQLprod = SQLprod & " AND ProdVisibile=" & strTrue
  SQLprod = SQLprod & " ORDER BY ProdList, ProdNome" & LangArea
  '	Response.Write(SQLprod)
  '	Response.End
  Set rsProd = Server.CreateObject("ADODB.Recordset")
  rsProd.Open SQLprod, Connection, adOpenStatic, adLockReadOnly 

  If Not rsProd.EOF Then 
  '''***Verifica disponibilità prodotto e quantita (dopo acquisto)
  CartMessaggiCliente() 
  If FixDatiInput(Request("ldes"))<>"" Then '''messaggio aggiunto listaDesideri - DA FARE in popJquery %>

  <div class="alert alert-success">
  <p>Grazie!<br />
    L'articolo è stato aggiunto alla Lista dei desideri.</strong></p>
  </div>
  <% End If %>
  <div id="shop-details">
  <% If MostraIntestazioneTab=False AND TipoUtente=999 Then %>
  <h3>Dettagli e prezzi </h3>
  <% End If %>
  <br>
  <div class="no-table-xs">
  <table class="table table-striped">
    <% ''data-filter="#filter" data-page-size="5" data-page-previous-text="prev" data-page-next-text="next" %>
    <% If MostraIntestazioneTab=True Then %>
    <thead>
      <tr>
        <% If ProdFototExtra=True AND bolMostrFoto=True Then %>
        <th width="75" class="text-center" ><%= etiFoto %></th>
        <% End If %>
        <% If ProdCodVedi=True AND bolMostraCod=True Then  %>
        <th ><%= etiCodice %></th>
        <% End If %>
        <th><%= etiProdotto %></th>
        <% If ProdDataVedi=True Then %>
        <th ><%= LData %></th>
        <% End If '***ProdDataVedi %>
        <% If opzMisure=True AND MisureID>0 AND bolMostraMisure=True Then  %>
        <th ><%= etiMisure %></th>
        <% End If '***opzMisure %>
        <% If opzColore>0 AND opzColore<3 AND SchColore<>"" Then %>
        <th ><%= etiColore %></th>
        <% End If '*** opzColore%>
        <% If opzTaglie=True AND len(SchTaglie)>0 Then  %>
        <th ><%= LTaglie %></th>
        <% End If'*** opzTaglie %>
        <% If PrezzoVisibile=True Then %>
        <th class="text-right"><%= etiPrezzo %> &#8364;</th>
        <% End If %>
        <% If ShoppingCart=True Then %>
        <th class="text-center"><%= lquantita %></th>
        <th ><%= lcompra %></th>
        <% End If '** ShoppingCart%>
        <% If opzListaAcquisti = True Then %>
        <th width="80" class="text-center" ><%= etiListaAcquisti %></th>
        <% End If '***opzListaAcquisti %>
      </tr>
    </thead>
    <% End If  '*** MostraIntestazioneTab %>
    <tbody>
      <% 
      'INIZIO DELLA VISUALIZZAZIONE DEI PRODOTTI
      row = 1
      Do While not rsProd.EOF  
        ProdottoID = rsProd("ProdottoID")
        NomeRiga = rsProd("ProdNome" & LangArea)
        FotoM = rsProd("FotoM")
        Foto = rsProd("Foto")
        If opzMisure=True Then
          ProdMisure = rsProd("ProdMisure")
          MisureTipo = rsProd("MisTipo")
        End If
        ProdUM = rsProd("ProdUM")
        ProdGiacenza = rsProd("ProdGiacenza")
        ProdGiacenzaVerifica = rsProd("ProdGiacenzaVerifica")
        ProdFuoriProduzione = rsProd("ProdFuoriProduzione")
        ProdMinOrd = FixNumInt(rsProd("ProdMinord"),1)
        ProdMaxOrd = rsProd("ProdMaxOrd")
        If ProdMaxOrd = 0 Then ProdMaxOrd = 100
        For i=1 to 3
          ProdTxt(i) = rsProd("ProdTxt" & i)
          ProdNum(i) = rsProd("ProdNum" & i)
        Next
        ProdCartellaID = FixNumInt(rsProd("ProdColoriCartellaID"),0)
        If ProdDataVedi=True Then
          ProdDataInizio = rsProd("ProdData1")
          ProdDataFine = rsProd("ProdData2")
        End If
        ProdPrezzo = rsProd("ProdPrezzo")
        ProdSconto = rsProd("ProdSconto")
        ProdIva = rsprod("ProdIva")
        ProdListino1 = rsProd("ProdListino1")
        ProdListino2 = rsProd("ProdListino2")
        ProdListino3 = rsProd("ProdListino3")
        ProdListino1Sconto = rsProd("ProdSconto1")
        ProdListino2Sconto = rsProd("ProdSconto2")
        ProdListino3Sconto = rsProd("ProdSconto3")
        ProdDisponibilitaSel = rsProd("ProdDisponibilita")
        ProdTipoTrasporto = rsProd("ProdTipoTrasporto")
        '*** elaborazione dati
        If NomeRiga="" OR IsNull(NomeRiga) Then NomeRiga = SchNome
        If ProdFototExtra=True Then 
          If FotoM<>"" AND Not IsNull(FotoM) Then FotoM = eSImgPerc & "thumb/" & FotoM
          If Foto<>"" Then IcoZoomSrc = eSImgPerc & "zoom/" & Replace(Foto, ".", "_z.")
          If bolEsisteImg(IcoZoomSrc)=False Then IcoZoomSrc = eSImgPerc & rsProd("Foto")
        End If	'ProdFototExtra
        If opzMisure=True AND MisureID>0 Then
          If ProdMisure<>"" Then arrMisureVal = split(ProdMisure,"|",-1,1)
          If MisureTipo<>1 Then		'valori numerici
            arrMisureEti = split(rsProd("MisNome_"& l(lang)),"|",-1,1)
            arrMisureUnita = split(rsProd("MisUnita"),"|",-1,1)
          End If
        End If
        If lang<>LangPred Then 
          If NomeRiga="" OR IsNull(NomeRiga) Then NomeRiga = rsProd("ProdNome" & LangAreaPred)
          If rsProd("MisNome_"& l(lang))="" Then arrMisureEti = split(rsProd("MisNome_"& l(LangAreaPred)),"|",-1,1)
        End If
        '*** visibilità prezzi e carrello
        ShoppingCartRiga = ShoppingCart		    ' carrello attivo in base a impostaz. generale
        PrezzoVisibileRiga = PrezzoVisibile	  ' visibilità prezzo riga in base a impostaz. generale
        MostraPrezzoProdotto()
        If PrezzoPub>0 AND PrezzoVisibileRiga=True Then	
          If ShoppingCart=True Then ShoppingCartRiga = True 'solo se condizione generale è True
        Else
          ShoppingCartRiga = False
          PrezzoVisibileRiga = False
        End If
        '*** giacenza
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
        '*** Trasporto
        SELECT CASE TipoTrasporto
          CASE 1
            trasportoStile = "text-success"
            trasportoTxt = "Trasporto gratuito"

          CASE 2
            trasportoStile = "text-danger"
            trasportoTxt = "Trasporto ingombranti"
            'trasportoTxt = "ATTENZIONE! Questo prodotto è soggetto a particolare condizioni di trasporto.<br>Leggi le Condizioni di Vendita per maggiori dettagli"

          CASE Else
            trasportoStile = "text-info"
            trasportoTxt = "Trasporto standard"
        END SELECT 
        '*** azione FORM
        If ProdDisponibilitaSel>GiacenzaMaxStatusAcquistabile AND opzChiediInfoxProdDisponibilita=True Then 
          AzioneProdCart = "/easyStore/Contatti.asp"
        Else
          AzioneProdCart="/easyCommerce/CartAgg.asp"
        End If 

        '*** colori acquistabili riga per riga  
        If opzColore=3 AND CartellaID>0 Then
        %>
        <!--#include virtual="/easyStore/colori/CartellaTableShop_inc.asp"-->
        <% 
        Else 
        '*** Per test		
        'PrezzoVisibile=True
        'PrezzoVisibileRiga=True
        'ShoppingCartRiga=True 
    %>
    <form name="shop<%= ProdottoID %>" id="shop<%= ProdottoID %>" method="post" action="<%= AzioneProdCart %>">
      <tr>
        <% If ProdFototExtra=True AND bolMostrFoto=True Then %>
        <td>
        <% If FotoM<>"" Then %>
          <a class="fancybox" data-fancybox-group="ProductsRow" title="<%= Nomeriga %>"  href="<%= IcoZoomSrc %>" target="_blank"><img src="<%= FotoM %>" alt="<%= Nomeriga %>" title="<%= Nomeriga %>" class="img-fluid" style="max-width:800px;"></a>
          <% End If %>
          </td>
        <% End If %>
        <% If ProdCodVedi=True AND bolMostraCod=True AND TipoUtente=999 Then  %>
        <td><%= rsProd("ProdCod") %></td>
        <% End If %>
        <td class="nomeriga">
        <div class="border border-secondary rounded-pill">
          <%= rsProd("ProdCod") %> &nbsp;<%= Nomeriga %></div>
          <% If sconto>0 Then %>
            <br><span class="evidword"><%=etiSconto %>&nbsp;<%= sconto %>%</span>
          <% End If %>
          <% If Request.Cookies("user")("STU")>0 Then %>
            <br><span class="evidword">&nbsp;+ <%= Request.Cookies("user")("STU") %>%</span>
          <% End If %>
          <% For i= 1 to 3 %>
          <% If rsProd("ProdBool"&i)=bolTrue Then %>
          <br><%= LProdBool(i) %>
          <% End If %>
          <% Next %>

          <% If opzProdDisponibilita=True AND ProdDisponibilitaSel<>"" AND NOT IsNull(ProdDisponibilitaSel) Then %>
          <div class="<%= arrProDispStile(ProdDisponibilitaSel) %>"><%= MostraArrayEti(arrProDisp, ProdDisponibilitaSel) %></div>
          <% End If %>
          <% If MsgProdDisp<>"" Then Response.write MsgProdDisp%>
        </td>
        <% If ProdDataVedi=True Then %>
        <td ><% If ProdDataInizio <> "" Then %>
          <span class="info">dal</span> <%= ProdDataInizio %> &nbsp;&nbsp;
          <% End If %>
          <% If ProdDataFine <> "" Then %>
          <span class="info">al</span> <%= ProdDataFine %>
          <% End If %>
        </td>
        <% End If 'ProdDataVedi %>
        <% If opzMisure=True AND MisureID>0  AND bolMostraMisure=True Then  %>
        <td>
        <% 
        If rsProd("ProdMisure")<>"" AND Not IsNull(rsProd("ProdMisure")) Then
          If MisureTipo=1 Then
            CreaSelect "RigaNote", ProdMisure, "" 
          Else		'MisureTipo=0 Then
            For i=0 To (Ubound(arrMisureEti))
              If UBOUND(arrMisureVal,1)>=i Then MisureVal = trim(arrMisureVal(i))
              If MisureVal<>"" AND Not IsNull(MisureVal) Then
              Response.Write(arrMisureEti(i)& " ")
              Response.Write(MisureVal & " ")
              If UBOUND(arrMisureUnita,1)>=i Then Response.Write(arrMisureUnita(i))
              Response.Write("<br />")
              End If
            Next
          End If 
        End If
      %>
      </td>
      <% End If   '*** opzmisure=True %>
      <% If opzColore>0 AND opzColore<3 AND SchColore<>"" Then %>
      <td>
        <% 
        If SchColore<>"" Then
        '''** conto i colori
          arrRecordsColor = split(SchColore,"|",-1,1)
          SchColoreTot = Ubound(arrRecordsColor)
          If SchColoreTot>0 Then
            CreaSelect "RigaNote", SchColore, ""	'EtiScegliColore
          Else
            SchColore =  replace(SchColore,"|","")
            Response.Write(SchColore)
          End If
        End If	' SchColore<>""  %>
      </td>
      <% 
      End If '*** opzColore%>
      <% If opzTaglie=True AND len(SchTaglie)>0 Then  %>
      <td>
        <% CreaSelect "RigaNote", SchTaglie, "" 'EtiScegliTaglia %>
      </td>
      <% End If ''opzTaglie %>
    <% If PrezzoVisibile=True Then %>
    <td nowrap="nowrap">
        <% If PrezzoVisibileRiga=True Then %>
        <!--<div title="<%= trasportoTxt %>" data-bs-toggle="tooltip" class="float-start"><i class="fas fa-truck <%= trasportoStile %>"></i></div>-->
          <span class="prodprezzo"><%= euro(PrezzoPub) %> €</span>
          <% If ListinoBase>PrezzoPub Then %>
          <br><span class="barrato"><%= etiPrezzoListino %> &#8364; <%= Euro(ListinoBase) %> €</span>
          <% End If %>
          <% End If 'PrezzoVisibileRiga=True %>
          <% If TipoUtente>= eSUtentePrezzoScorporato AND TipoUtente=999 Then %>
          <div class="float-end text-left ml-5" title="<%= LImponibile %>: <%= Euro(PrezzoImponibile) %>&#8364;<br><%= LPercIVA %> <%= ProdIva %>: <%= Euro(PrezzoIVAImporto)%>&#8364" data-bs-toggle="tooltip"><span class="fas fa-info"></span></div>
          <% End If 'TipoUtente>eSUtentePrezzoScorporato %>
          <span class="float-end"><%= MostraProdInCarrello(ProdottoID) %></span>
      </td>
      <% End If 'PrezzoVisibile %>
      <td class="text-center">
        <% If ShoppingCartRiga=True Then  %>
          <% If ProdMinord>1 Then 'select %>
            <select class="form-select" name="qta" >
              <% For i=ProdMinord to ProdMaxOrd %>
              <option value="<%= i %>"><%= i %></option>
              <% Next %>
            </select>
          <% Else %>
            <% If TipoUtente<999 Then 'pulsanti + e -%>
              <div style="display:inline-block;">

                <div data-id="<%= ProdottoID %>" class="input-group input-qta">
                  
                  <div class="input-group-prepend">
                    <button type="button" data-way="down" data-min="<%= ProdMinOrd %>" data-max="<%= ProdMaxOrd %>" class="btn minus-btn"><i class="fa fa-minus"></i></button>
                  </div>
                  <input type="text" id="qty_input_<%= ProdottoID %>" class="form-control qty_input" value="<%= ProdMinOrd %>" min="<%= ProdMinOrd %>" max="<%= ProdMaxOrd %>" step="1">
                  <div class="input-group-prepend">
                    <button class="btn plus-btn" type="button" data-way="up" data-min="<%= ProdMinOrd %>" data-max="<%= ProdMaxOrd %>" ><i class="fa fa-plus"></i></button>
                  </div>


                </div>
                <input id="shop-quantita" class="form-conrol" name="qta" type="hidden" value="<%= ProdMinOrd %>">
              </div>
            <% Else 'campo numerico semplice %>
              <input type="number" min="<%= ProdMinOrd %>" <% If ProdMaxOrd>0 Then %>max="<%= ProdMaxOrd %>" <% End If %> step="1" value="<%=  ProdMinOrd%>" class="form-control shop-quantita" name="qta"> &nbsp;<%= ProdUM %>
            <% End If %>
        <% End If 'ProdMinord %>
       
      <% End If 'ShoppingCartRiga = True %>
    </td>
    <td class="text-center">



      <%
      
      '***** ORDINA
      If ProdDisponibilitaSel>GiacenzaMaxStatusAcquistabile AND opzChiediInfoxProdDisponibilita=True Then %>
        <input name="VarNome" type="hidden" value="<%= VarNome %>" />
        <input name="SettoreNome" type="hidden" value="<%= SettoreNome %>" />
        <input name="CategoriaNome" type="hidden" value="<%= CategoriaNome %>" />
        <input name="SchedaTitolo" type="hidden" value="<%= SchNome %>" />
        <input name="SchedaIco" type="hidden" value="<%= SchedaIco %>" />
        <input name="ProdottoNome" type="hidden" value="<%= Nomeriga %>" />
        <input name="ProdottoPrezzo" type="hidden" value="<%= PrezzoPub %>" />
        <button class="btn btn-warning" type="submit" title="<%= BtnProcediOrdine %>"><%= MostraProdInCarrello(ProdottoID) %> <span class="fas fa-envelope"></span> </button>
      <% Else '***** COMPRA 
            If ShoppingCartRiga=True Then
            %>
        <input name="pg" type="hidden" value="<%= pg %>">
        <input name="CategoriaCOD" type="hidden" value="<%= CategoriaCOD %>">
        <input name="SchedaID" type="hidden" value="<%= SchedaID %>">
        <input name="ProdottoID" type="hidden" value="<%= ProdottoID %>">
        <button class="btn btn-outline-primary btn-pill" type="submit"><span title="<%= btnAddCart %>" data-bs-toggle="tooltip" class="fas fa-shopping-cart hidden"></span> <%= lcompra %></button> 
      <% 
        End If    'ShoppingCartRiga
      End If ''ProdDisponibilitaSel %>
    </td>
    <% If opzListaAcquisti = True Then  %>
    <td class="text-center" ><button  title="<%= etiAggiungiLista %>" data-bs-toggle="tooltip" type="button" class="btn btn-sm btn-warning" onClick="CartToDesideri(<%= ProdottoID %>)" ><span class="fas fa-heart"></span></button>
    </td>
    <% End If ''opzListaAcquisti %>
  </tr>
  </form>
  <% 	End If 'opzcolore 
  row = row+1
  rsProd.MoveNext
  Loop		
  rsProd.Close
  Set rsProd = Nothing 
  %>
    </tbody> 
  </table>
  </div><!-- no-table-xs-->
  <% If FixNumInt(Request.Cookies("MiniCartItems"),-1)>0 OR request("cart")<>"" Then %>
  <div class="text-center"><a href="/easyCommerce/index.asp" class="btn btn-pill btn-secondary"><%= EtiGoCart %></a></div>
  <% End If  %>
  <%
  If MostraRigheProd = True AND PrezzoVisibile = True Then 
  MostraMsgPrezziIvati()	
  End If	' MostraRigheProd = True AND PrezzoVisibile = True
  %>
  </div>
  <%
    End If	'rs.EOF

  End If 	'MostraRigheProd = True
End SUB

If SchMultiProd=True Then TabProdotti(SchedaID)
%>
