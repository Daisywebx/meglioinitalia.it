<!--#include virtual="/easyAdmin/ASPheader.asp"-->
<!--#include virtual="/easyStore/setup/CnfStore.asp"-->
<% 
ModuloID = 2

Dim BoxFull
Dim SelezioneAttiva
Dim SelectSQL, OrdinaSQL
Dim MostraPrezzo
Dim ColVisibili

BoxMostra = lcase(request("sel"))
BoxVisibili = FixNumInt(request("col"),0)

ConnectionApri()
%>
<!--#include virtual="/easyStore/BoxEvid_inc.asp"-->
<% ConnectionChiudi() %>
