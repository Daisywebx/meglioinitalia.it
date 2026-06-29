<%
Option Explicit
Dim I18N_DefaultLang, I18N_FallbackChain

Sub LangInit(defaultLang, fallbackCsv)
    I18N_DefaultLang = defaultLang
    I18N_FallbackChain = Split(fallbackCsv, ",")
End Sub

Function T(key, moduleId, lang)
    If IsEmpty(lang) Or lang = "" Then lang = I18N_DefaultLang
    Dim chain : chain = BuildChain(lang, I18N_FallbackChain, I18N_DefaultLang)
    Dim needle : needle = LCase(Trim(CStr(key))) & "|" & CInt(moduleId)
    Dim i, ln, map

    For i = 0 To UBound(chain)
        ln = chain(i)
        Set map = GetLangMap(ln)
        If map.Exists(needle) Then T = map(needle) : Exit Function
    Next

    For i = 0 To UBound(chain)
        ln = chain(i)
        Set map = GetLangMap(ln)
        needle = LCase(Trim(CStr(key))) & "|0"
        If map.Exists(needle) Then T = map(needle) : Exit Function
    Next
    T = "[" & key & "]"
End Function

Private Function BuildChain(lang, fallbackArr, defLang)
    Dim tmp: ReDim tmp(0): tmp(0) = lang
    Dim i
    For i = 0 To UBound(fallbackArr)
        If LCase(fallbackArr(i)) <> LCase(lang) Then tmp = AppendUnique(tmp, fallbackArr(i))
    Next
    If LCase(defLang) <> LCase(lang) Then tmp = AppendUnique(tmp, defLang)
    BuildChain = tmp
End Function

Private Function AppendUnique(arr, val)
    Dim i, found : found = False
    For i = 0 To UBound(arr) : If LCase(arr(i)) = LCase(val) Then found = True
    Next
    If Not found Then ReDim Preserve arr(UBound(arr) + 1) : arr[UBound(arr)] = val
    AppendUnique = arr
End Function

Private Function GetLangMap(lang)
    Dim appKey : appKey = "i18n_" & LCase(lang)
    If IsObject(Application(appKey)) Then Set GetLangMap = Application(appKey) : Exit Function

    Dim xml, path, node, dict, labels
    path = Server.MapPath("../lang_cache/lang-" & lang & ".xml")
    Set dict = Server.CreateObject("Scripting.Dictionary")
    dict.CompareMode = 1 ' TextCompare

    Set xml = Server.CreateObject("Microsoft.XMLDOM")
    xml.async = False : xml.validateOnParse = False
    If xml.Load(path) Then
        Set labels = xml.getElementsByTagName("label")
        For Each node In labels
            Dim k, m, val
            k = LCase(Trim(node.getAttribute("key")))
            m = CInt(node.getAttribute("module"))
            val = node.text
            dict(k & "|" & m) = val
        Next
    End If

    Application.Lock : Set Application(appKey) = dict : Application.UnLock
    Set GetLangMap = dict
End Function
%>
