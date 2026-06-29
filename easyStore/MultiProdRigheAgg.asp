<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<%
If TipoUtente<Redazione Then
	Response.Redirect "/easyAdmin/index.asp"
End If
ModuloID = 2


Dim SqlBatch, SqlBatchSel
Dim SchedaID
Dim ProdFSpedMulti, ProdDisponibilitaMulti, ProdTipoTrasporto
Dim PrezzoMulti, ProdListino1Multi, ProdListino2Multi
Dim ProdGiacenza, ProdGiacenzaVerifica, ProdFuoriProduzione
DIm ModVariazPrezzo, RadioVariazPrezzo, VariazPrezzo
Dim ProdScontoMulti
Dim CongParametri

SchedaID = Request.Form("SchedaID")
CategoriaID = Request.Form("CategoriaID")
CategoriaCOD = Request.Form("CategoriaCOD")
ProdFSpedMulti = Request.Form("ProdFSpedMulti")
ProdDisponibilitaMulti = Request.Form("ProdDisponibilitaMulti")
ProdTipoTrasporto = Request.Form("ProdTipoTrasporto")
PrezzoMulti = Request("PrezzoMulti")
ProdListino1Multi = Request("ProdListino1Multi")
ProdListino2Multi = Request("ProdListino2Multi")
ProdScontoMulti = Request("ProdScontoMulti") 
ProdGiacenza = FixNumInt(Request("ProdGiacenza"),0) 
ProdGiacenzaVerifica = Request("ProdGiacenzaVerifica") 
ProdFuoriProduzione = Request("ProdFuoriProduzione") 
ModVariazPrezzo = Request("ModVariazPrezzo")
RadioVariazPrezzo = lcase(Request("RadioVariazPrezzo"))
VariazPrezzo = FixNumInt(Request("VariazPrezzo"),0)

If Not IsNumeric(PrezzoMulti) OR IsNull(PrezzoMulti) OR PrezzoMulti="" Then PrezzoMulti= 0
If Not IsNumeric(SchedaID) OR IsNull(SchedaID) OR SchedaID="" Then SchedaID= 0


'' controlli
If ProdFSpedMulti="" OR IsNull(ProdFSpedMulti) Then ProdFSpedMulti="0"
If ProdTipoTrasporto="" OR IsNull(ProdTipoTrasporto) Then ProdTipoTrasporto="0"

If IsNull(ProdFSpedMulti) Then ProdDisponibilitaMulti=""
If PrezzoMulti<>"" Then 
	PrezzoMulti=Replace(PrezzoMulti,",",".")
	If Isnumeric(PrezzoMulti)=False Then
		errorform "C'è un errore nel "& etiPrezzo &" inserito", backpage
	End If
Else
	PrezzoMulti = 0
End if
If ProdListino1Multi<>"" Then 
	ProdListino1Multi=Replace(ProdListino1Multi,",",".")
	If Isnumeric(ProdListino1Multi)=False Then
		errorform "C'è un errore nel " & Listino1Eti & " inserito", backpage
	End If
Else
	ProdListino1Multi = 0
End If

If ProdListino2Multi<>"" Then 
	ProdListino2Multi=Replace(ProdListino2Multi,".",",")
	If Isnumeric(ProdListino2Multi)=False Then
		errorform "C'è un errore nel " & Listino2Eti & " inserito", backpage
	End If
Else
	ProdListino2Multi = 0
End if
If ProdScontoMulti="" OR IsNull(ProdScontoMulti) OR IsNumeric(ProdScontoMulti=False) Then ProdScontoMulti = 0

If len(PrezzoMulti)>20 Then PrezzoMulti= left(PrezzoMulti,20)
If len(ProdListino1Multi)>20 Then ProdListino1Multi= left(ProdListino1Multi,20)
If len(ProdListino2Multi)>20 Then ProdListino2Multi= left(ProdListino2Multi,20)
If len(ProdScontoMulti)>20 Then ProdScontoMulti= left(ProdScontoMulti,20)

''Costruisco  il sql di selezione da aggiornare
CongParametri = ""
SqlBatchSel = " SET "
If ProdFSpedMulti<>0 AND request("modPeso")="1" Then 
	SqlBatchSel = SqlBatchSel & CongParametri &" ProdFSped="&ProdFSpedMulti
	CongParametri = ", "
End If
If ProdTipoTrasporto<>0 AND request("modTrasporto")="1" Then 
	SqlBatchSel = SqlBatchSel & CongParametri &" ProdTipoTrasporto="& ProdTipoTrasporto
	CongParametri = ", "
End If
If ProdDisponibilitaMulti<>"" AND request("modDisponibilita")="1" Then 
	SqlBatchSel = SqlBatchSel & CongParametri & " ProdDisponibilita="&ProdDisponibilitaMulti
	CongParametri = ", "
End If
If PrezzoMulti<>0 AND request("modPrezzo")="1" Then 
	SqlBatchSel = SqlBatchSel &CongParametri & " ProdPrezzo=" & PrezzoMulti
	CongParametri = ", "
End If
If ProdScontoMulti<>0 AND request("modSconto")="1" Then 
	SqlBatchSel = SqlBatchSel & CongParametri & " ProdSconto='" & ProdScontoMulti & "'"
	CongParametri = ", "
End If

If request("modGiacenza")="1" Then 
	SqlBatchSel = SqlBatchSel & CongParametri & " ProdGiacenza=" & ProdGiacenza 
	CongParametri = ", "
End If
If request("modGiacenzaVerifica")="1" Then 
	SqlBatchSel = SqlBatchSel & CongParametri & " ProdGiacenzaVerifica='" & ProdGiacenzaVerifica & "'"
	CongParametri = ", "
End If
If request("modFuoriProduzione")="1" Then 
	SqlBatchSel = SqlBatchSel & CongParametri & " ProdFuoriProduzione='" & ProdFuoriProduzione & "'"
	CongParametri = ", "
End If
'***ModVariazPrezzo
If ModVariazPrezzo="1" Then
	If RadioVariazPrezzo="aumenta" Then
	  SqlBatchSel = SqlBatchSel &CongParametri & " ProdPrezzo=(ProdPrezzo*(100+"& VariazPrezzo &")/100)" 
	Else		'diminuisci
	  SqlBatchSel = SqlBatchSel &CongParametri & " ProdPrezzo=(ProdPrezzo/(100+"& VariazPrezzo &")*100)"    
	End If
	CongParametri = ", "
End If
'If ProdListino1Multi<>0 Then 
'	SqlBatchSel = SqlBatchSel &CongParametri & " ProdListino1='" & ProdListino1Multi & "'"
'	CongParametri = ", "
'End If
'If ProdListino2Multi<>0 Then 
'	SqlBatchSel = SqlBatchSel &CongParametri & " ProdListino2='" & ProdListino2Multi & "'"
'	CongParametri = ", "
'End If

If SchedaID<>"" AND Not IsNull(SchedaID) Then 	''*** Modifico caratteristiche per ogni singola scheda
	SqlBatch="UPDATE Catprodotti"
	SqlBatch = SqlBatch & SqlBatchSel
	SqlBatch = SqlBatch & " WHERE SchedaID=" & SchedaID
	
	backPage = "/easyStore/ProdMod.asp?SchedaID=" & SchedaID
Else	''*** Modifico caratteristiche per ogni settore/ categoria / sottocategoria
	SELECT CASE len(CategoriaID)
		Case 3
		SqlBatch = "Update (Catprodotti right JOIN CatSchede ON CatSchede.SchedaID = Catprodotti.SchedaID) LEFT JOIN (Settore RIGHT JOIN Categoria ON Settore.SettoreID = Categoria.SettoreID) ON CatSchede.CategoriaID = Categoria.CategoriaID"
		SqlBatch = SqlBatch & SqlBatchSel
		SqlBatch = SqlBatch & " Where Settore.SettoreID='"& CategoriaID & "'"

		CASE 6
		SqlBatch = "Update (Catprodotti right JOIN CatSchede ON CatSchede.SchedaID = Catprodotti.SchedaID) LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID"
		SqlBatch = SqlBatch & SqlBatchSel
		SqlBatch = SqlBatch & " Where Categoria.CategoriaID='"& CategoriaID & "'"
		
		CASE 9
		SqlBatch = "Update ((Catprodotti right JOIN CatSchede ON CatSchede.SchedaID = Catprodotti.SchedaID)  LEFT JOIN Categoria ON CatSchede.CategoriaID = Categoria.CategoriaID) LEFT JOIN SottoCategoria ON Categoria.CategoriaID = SottoCategoria.CategoriaID"
		SqlBatch = SqlBatch & SqlBatchSel
		SqlBatch = SqlBatch & " Where SottoCategoria.SubCatID='"& CategoriaID & "'"
	END SELECT
	backPage = "/easyStore/batch/ProdBatchMultiMod.asp?CategoriaID=" & CategoriaID 
End If
'Response.Write(SqlBatch)
'Response.End
If CongParametri = "" Then
	errorform "Nessun parametro selezionato: non è stata applicata alcuna modifica", backpage
End If
If errore=0 Then
	ConnectionApri()
	Connection.Execute SqlBatch
	ConnectionChiudi()
End If		'errore =0


If errore=0 Then
	backPage = backPage & "&esito=1"
	Response.Redirect backPage 
Else
	Response.Write("Si è verificato un errore: " & err.description)
End If
%> 

