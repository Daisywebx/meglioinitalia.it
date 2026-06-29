<% 
Dim FotoID, Didascalia, FotoSeo
Dim FotoCrop, FotoClassSpecial 
Dim FotoZoomFile, FotoZoom, FotoZoomW, FotoZoomH 
Dim arrFoto, TotFoto
Dim FotoGruppo, FotoList
Dim ContaCampi
Dim conta
Dim bg
Dim rs2, Sql2
Dim i_foto

ReDim titolo(LangMax)
ReDim didascalia(LangMax)
Redim FotoSeo(LangMax)

SELECT CASE ModuloID
	Case 1
	TblRifID = "PageID"
	modPercFile = eNIcoPerc
	Case 2
	TblRifID = "SchedaID"
	modPercFile = eSIcoPerc
	Case 6
	TblRifID = "EventiID"
	modPercFile = eEvIcoPerc
END SELECT

UploadID = FixNumInt(request(TblRifID),0)
If UploadID=0 Then UploadID = FixNumInt(request("ID"),0)

'*** Legge dati dal DB 
SQL = "SELECT FotoExtraID, Foto, FotoList, FotoW, FotoH, FotoZoom, FotoZoomW, FotoZoomH, FotoVisibile, FotoGruppo, FotoCrop, FotoClassSpecial"
For i_foto = 1 to LangMax
	If eval("lang"& i_foto)= True Then
		SQL = SQL & " , FotoExtra.FotoT"&suffix(i_foto)&", FotoExtra.FotoD" & suffix(i_foto) & ", FotoSeo" & suffix(i_foto)
	End If
Next
SQL = SQL & " FROM FotoExtra WHERE "& TblRifID &"=" & eval(TblRifID)
SQL  = SQL & " AND FotoGruppo=9"
SQL  = SQL & " ORDER BY FotoGruppo, FotoList"
'Response.Write(SQL)
'Response.End
rs.Open SQL, Connection, adOpenStatic, adLockReadOnly
If rs.EOF Then
	azione = "inserisci"
	TotFoto = -1
Else
	azione = "modifica"
	arrFoto = rs.GetRows()
	TotFoto = UBound(arrFoto,2)
End If
rs.Close


'*** INVIO NUOVA IMMAGINE
	FotoList = TotFoto+2	''***ATTENZIONE! L'array parte da 0,... la nuova foto partirà da +2 
	%>

<form action="/easyPages/AccordionAgg.asp" method="post" enctype="multipart/form-data" class="form-default" name="FrmFotoRiga_0" id="FrmFotoRiga_0">
  <div class="panel panel-default">
    <div class="panel-heading bg-arancio">
      <h4 class="panel-title">Inserisci nuovo blocco</h4>
    </div>
    <table cellpadding="2" cellspacing="1" class="table table-sm table-striped">
      <tbody>
        <tr>
          <td > <% 
		  	For i = 1 to LangMax
				If eval("lang"& i)= True Then 
			 %>
            <label class="clearfix"><% If ModMultiLingua = True Then %><div class="float-start"><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" class="float-start" alt="<%= ltxt(i) %>" />&nbsp;</div><% End If %>&nbsp;&nbsp;<%= etiTitolo %></label>
            <br>
            <input name="titolo<%= i %>" type="text" size="45" class="form-control" style="width:86%;float:left;" />
            &nbsp;
            <% CheckLunghezzaTesto "frm" & FotoID & "titolo"& i , 100 %>
   
  
            <label><% If ModMultiLingua = True Then %><div class="float-start"><img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" class="float-start" alt="<%= ltxt(i) %>" />&nbsp;</div><% End If %>&nbsp;&nbsp;<%= etiTesto %></label>
            <br>
            <textarea name="Didascalia<%= i %>" cols="43" rows="3" class="form-control" style="width:86%;float:left;"></textarea>
            <div id="chars"></div><br>
            <% 'CheckLunghezzaTesto "frm"& FotoID & "Didascalia" & i, 300 %>
            <div class="clear"></div>
           	<% End If 'eval("lang"& i)
			Next
			%>
</td>
          <td><label>Immagine</label>
            <br>
            <div class="cont-ico">
              <div id="prev_foto"></div>
            </div>
            <input name="foto" id="foto" type="file" class="filestyle" data-input="false" data-btnClass="btn-secondary btn-sm" data-text="&nbsp;<%= BtnScegliFile %>&nbsp;" data-badge="true" data-badgeName="badge-danger"></td>

          <td width="100" align="center" valign="baseline"><br>
<br>
<br></td>
        </tr>
        <tr>
          <td colspan="3" class="text-center"><input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
            <input name="UploadID" type="hidden" value="<%= UploadID %>" />
            <input name="ModuloID" type="hidden" value="<%= ModuloID %>" />
            <input name="FotoList" type="hidden" id="FotoList" value="<%= FotoList %>" />
          <button type="submit" class="btn btn-sm btn-primary"><i class="bi bi-plus-lg"></i> &nbsp;<%= btnAdd %></button></td>
        </tr>
      </tbody>
    </table>
  </div>
  <!--panel-->
</form>
<% 

'***Mostra foto suddivise per gruppo
i_gruppo = 9
%>
<div class="clear" id="tabs-<%= i_gruppo %>">
  <% If TotFoto>-1 Then %>
  <div class="panel panel-default">
    <div class="panel-heading bg-azzurro">
      <h4 class="panel-title">Elenco blocchi</h4>
    </div>
    <table width="100%" align="center" cellpadding="2" cellspacing="1" class="table table-sm table-bordered table-striped">
      <tr>
        <th colspan="2" class="text-center">FotoID</th>
        <th width="60" class="text-center"><%= etiOrdinamento %></th>
        <th width="80" class="text-center"><%= EtiAnteprima %></th>
        <th width="80" class="text-center" >Upload</th>
        <th width="50" class="text-center"><%= etiRicrea %></th>
        <th width="50" class="text-center"><%= etiCrop %></th>
        <th class="text-left"><%= etiDettagli %></th>
        <th colspan="4" class="text-center"><%= etiAzioni %></th>
      </tr>
      <%
For i_foto=0 to TotFoto


	'Filtra per Gruppo
	If arrFoto(9,i_foto)= i_gruppo Then 
		fotom = ""
		foto = ""
	'If i_foto<=TotFoto Then 
		FotoID = arrFoto(0,i_foto)
		Foto = arrFoto(1,i_foto)
		FotoList = arrFoto(2,i_foto)
		FotoW = arrFoto(3,i_foto)
		FotoH = arrFoto(4,i_foto)
		FotoZoom = arrFoto(5,i_foto)
		FotoZoomW = arrFoto(6,i_foto)
		FotoZoomH  = arrFoto(7,i_foto)
		FotoGruppo = arrFoto(9,i_foto)
		FotoCrop = arrFoto(10,i_foto)
		FotoClassSpecial= arrFoto(11,i_foto)
		ContaCampi = 11
		For i = 1 to LangMax
			If eval("lang"& i)= True Then
				ContaCampi = ContaCampi + 1
				titolo(i) = arrFoto(ContaCampi,i_foto)
				ContaCampi = ContaCampi + 1
				didascalia(i) = arrFoto(ContaCampi,i_foto)
				If didascalia(i)<>"" Then didascalia(i) = replace(didascalia(i),"<br>", vbcrlf,1, -1, 0)
				ContaCampi = ContaCampi + 1
				FotoSeo(i) = arrFoto(ContaCampi,i_foto)
			End If
		Next
	'End If
	If foto<>"" Then 
	  fotom = replace(foto,".","_m.")
	  If fotom="" OR IsNull(fotom)  Then
		  fotom = NoFoto
	  Else
		  fotom = modPercFile & fotom
	  End If
	  If IsNull(FotoZoom) Then FotoZoom = 0
	  If foto<>"" AND FotoZoom<>"0" Then
		  FotoZoomFile = modPercFile & "zoom/" & replace(foto,".","_z.")
	  Else
		  FotoZoomFile = ""
	  End If
	  foto = modPercFile & foto
	Else
		fotom = NoFoto
	End IF
	If request("FotoID")=cstr(FotoID) Then
		bg = " class=""bg-success bg-opacity-25"""
	Else
		bg = ""
	End If
	conta = 1

  %>
      <form action="/easyPages/AccordionAgg.asp" method="post" enctype="multipart/form-data" name="FrmFoto<%= i_gruppo %>_<%= FotoList %>" id="FrmFoto<%= i_gruppo %>_<%= FotoList %>">
        <tr <%= bg %>>
          <td width="30" title="<%= BtnToggle %>" data-bs-toggle="tooltip"><button type="button" id="BtnRow_<%= FotoID %>" class="btn btn-sm btn-info" data-bs-toggle="collapse" data-bs-target="#TblRow_<%= FotoID %>" data-rigaID="<%= FotoID %>"><i class="bi bi-caret-down-square"></i></button></td>
          <td width="30" class="text-right"><a name="<%= FotoID %>" id="<%= FotoID %>">&nbsp;</a><strong><%= FotoID %></strong></td>
          <td align="center" ><input name="FotoList" type="text" id="NewList" value="<%=FotoList%>" size="2" /></td>
          <td class="text-center" ><a class="thumbnail" style="margin-bottom: 0px;" href="#" data-bs-toggle="modal" data-title="<%= TitoloPagina %>" data-caption="<%= arrFoto(1,i_foto) %>" data-image="<%= Foto %>" data-image-id="" data-bs-target="#image-gallery"> <img src="<%= fotom %>" style="width:100px;height:auto;" class="img-fluid" /></a>
            <div id="prev_foto<%= FotoID %>"></div></td>
          <td align="center" ><input name="foto" id="foto<%= FotoID %>" type="file" class="filestyle" data-input="false" data-btnClass="btn-secondary btn-sm" data-text="&nbsp;<%= BtnScegliFile %>&nbsp;" data-badge="true" data-badgeName="badge-danger"></td>
          <td class="text-center" ><% If foto<>"" Then  %><input name="FotoUpd" type="checkbox"  title="Aggiorna tutte le visualizzazioni disponibili dell'immagine" data-bs-toggle="tooltip" id="FotoUpd" value="1"  /><% End If %></td>
          <td class="text-center" ><% If foto<>"" Then  %><input name="FotoCrop" type="checkbox" id="FotoCrop" value="1" <%= checked(FotoCrop,1)%>  title="Adatta immagine alle proporzioni del contenitore" data-bs-toggle="tooltip">
            <input name="FotoCropOLD" type="hidden" value="<%= FotoCrop %>"><% End If %>
</td>
          <td class="text-left" ><% If titolo(LangPred)<>"" Then %>
            <strong><%= titolo(LangPred) %></strong><br>
            <% End If %>
            <% If Didascalia(LangPred)<>"" Then %>
            <%= FncDescrBreve(Didascalia(LangPred),8) %><br>
            <% End If %>
            <% If FotoSEO(LangPred)<>"" Then %>
            <a class="btn btn-danger" title="HTML Title" style="padding:2px 4px;" href="#"><img src="/easyAdmin/dashboard/images/icoSEO1.png"></a>&nbsp;<%= FotoSEO(LangPred) %><br>
            <% End If %><% If FotoW>0 Then %>
            <span class="info"><br>
            File: <%= Foto %><br>
            <%= Etifoto %>: <a class="linkfoto" style="margin-bottom: 0px;" href="#" data-bs-toggle="modal" data-title="<%= TitoloPagina %>" data-caption="<%= arrFoto(1,i_foto) %>" data-image="<%= Foto %>" data-image-id="" data-bs-target="#image-gallery"><%= FotoW %>x<%= FotoH %>px</a>
            <% If FotoZoom<>"0" Then %>
            <br />
            <a href="<%= FotoZoomFile %>" title="Immagine visibile al pubblico come zoom" data-bs-toggle="tooltip" data-lightbox="zoom" target="_blank">Zoom: <%= FotoZoomW %>x<%= FotoZoomH %>px
            <% End If %>
            </a></span><% End If 'foto %>

            <% If TipoUtente=999 Then %>
            <div class="input-group">
              <% If ModMultiLingua=True AND titolo(LangPred)<>"" Then %>
              <div class="col-sm-1"><img src="/easyAdmin/common/lang/flag_<%= l(LangPred) %>.png" width="20" height="20" alt="<%= ltxt(LangPred) %>" /></div>
              <% End If %>
              <div class="col-sm-11">
                <input name="titolo<%= LangPred %>" style="float:left;" id="titolo<%= LangPred %>" type="text" value="<%= titolo(LangPred) %>" size="40" />
                <div id="chars"></div>
                <% CheckLunghezzaTesto "titolo"& LangPred, 100 %>
              </div>
            </div>
            <% End If %></td>
          <td width="30" ><input type="hidden" name="ModuloID" value="<%= ModuloID %>" />
            <input type="hidden" name="FotoID" value="<%= FotoID %>" />
            <input type="hidden" name="ParamBack" value="<%= ParamBack %>" />
            <input type="hidden" name="UploadID" value="<%= UploadID %>" />
            <input type="hidden" name="FotoAlredyUp" value="<%= arrFoto(1,i_foto) %>" />
            <button class="btn btn-sm btn-warning" type="submit" title="<%= etiModifica %>&nbsp;riga" data-bs-toggle="tooltip"><i class="bi bi-arrow-clockwise-alt"></i></button></td>
          <td width="30" ><% If foto<>"" Then  %><button type="button" class="btn btn-info btn-sm" title=" <%= EtiCropImage %>" data-bs-toggle="tooltip" onClick="window.location.href='<%= modPercBase %>Foto/FotoCrop.asp?<%= TblRifID %>=<%= eval(TblRifID) %>&FotoID=<%= FotoID %>&CropSize=10&FotoGruppo=9<%= Paramback %>'"><i class="bi bi-crop"></i></button><% End If %>
</td>
          <td width="30" ><% If arrFoto(8,i_foto)=bolTrue Then %>
            <a class="btn btn-sm btn-light" href="/easyPages/foto/FotoVisibilita.asp?campo=visibile&amp;valore=False&amp;<%= TblRifID %>=<%= eval(TblRifID) %>&amp;FotoID=<%= FotoID %>&FotoGruppo=9&ModuloID=<%= ModuloID %>" title="<%= etivisibileON %>" data-bs-toggle="tooltip"><i class="bi bi-eye fa-lg link-dark"></i></a>
            <% Else  %>
            <a class="btn btn-sm btn-light" href="/easyPages/foto/FotoVisibilita.asp?campo=visibile&amp;valore=True&amp;<%= TblRifID %>=<%= eval(TblRifID) %>&amp;FotoID=<%= FotoID %>&FotoGruppo=9&ModuloID=<%= ModuloID %>" title="<%= etivisibileOFF %>" data-bs-toggle="tooltip"><i class="bi bi-eye-slash fa-lg grigio"></i></a>
            <% End If %></td>
          <td width="30" ><a class="btn btn-sm btn-light" title="<%= etiCancella %>&nbsp;riga" data-bs-toggle="tooltip" href="/easyAdmin/media/FotoCanc.asp?ID=<%= eval(TblRifID) %>&amp;FotoID=<%= FotoID %>&FotoGruppoSel=9&amp;ModuloID=<%= ModuloID %>&amp;ParamBack=<%= Server.urlEncode(ParamBack) %>"><i class="bi bi-trash3 fa-lg text-danger"></i></a></td>
        </tr>
        <tr class="hiddenRow collapse" id="TblRow_<%= FotoID %>">
          <td colspan="2">&nbsp;</td>
          <td colspan="11" align="center"><table cellpadding="2" cellspacing="1" class="table table-sm table-bordered">
              <% 
		  	For i = 1 to LangMax
				If eval("lang"& i)= True Then 
					%>
              <tr>
                <td width="15%"><% If ModMultiLingua = True Then %>&nbsp;<%= ltxt(i) %> <img src="/easyAdmin/common/lang/flag_<%= l(i) %>.png" class="form-flag" width="20" height="20" class="float-start" alt="<%= ltxt(i) %>" /><% End If %>
</td>
                <td ><div class="row">
                    <div class="col-sm-6">
                     
                      <label><%= etiTitolo %></label>
                      <br>
                      <input name="titolo<%= i %>" id="frm<%= FotoID %>titolo<%= i %>" type="text" class="form-control" value="<%= titolo(i) %>" style="width:86%;float:left;" />
                      &nbsp;
                      <% CheckLunghezzaTesto "frm" & FotoID & "titolo"& i , 100 %>
                      
                    </div>
                    <!--col-->
                    
                    <div class="col-sm-6">
                  
                      <label><%= EtiDescrizione %></label>
                      <br>
                      <textarea name="Didascalia<%= i %>" cols="43" rows="3" id="frm<%= FotoID %>Didascalia<%= i %>" class="form-control" style="width:86%;float:left;"><%= Didascalia(i) %></textarea>
                      <div id="chars"></div>
                      <% 'CheckLunghezzaTesto "frm"& FotoID & "Didascalia" & i, 300 %>
                      
                    </div>
                    <!--col--> 
                  </div></td>
              </tr>
              <% End If	'eval("lang"& i)
			Next 'For Lingue 
%>
            </table></td>
        </tr>
      </form>
      <% 
		End If	'arrFoto(9,i_foto)= i_gruppo
	Next 'TotFoto
	%>
    </table>
  </div>
  <!--panel-->
  <% End If %>
</div>
<!--i_gruppo-->



<!--Finestra modale gallery-->
<div class="modal fade" id="image-gallery" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header">
        <button type="button" class="btn-close" data-bs-dismiss="modal"><span aria-hidden="true">×</span><span class="sr-only"><%= BtnChiudi %></span></button>
        <h4 class="modal-title" id="image-gallery-title"></h4>
      </div>
      <div class="modal-body">
        <div class="text-center"><img id="image-gallery-image" class="img-fluid" style="margin:0 auto;" src=""></div>
        <div class="text-center" id="image-gallery-caption"></div>
      </div>
      <div class="modal-footer">
        <div class="col-md-2">
          <button type="button" class="btn btn-sm btn-light" id="show-previous-image"><i class="fas fa-chevron-left"></i> </button>
        </div>
        <div class="col-md-8"> </div>
        <div class="col-md-2">
          <button type="button" id="show-next-image" class="btn btn-sm btn-light"><i class="fas fa-chevron-right"></i> </button>
        </div>
      </div>
    </div>
  </div>
</div>
<!--modal - fine-->