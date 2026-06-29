<script id="template-upload" type="text/x-tmpl">
{% for (var i=0, file; file=o.files[i]; i++) { %}
    <tr class="template-upload fade">
        <td>
            <span class="preview"></span>
        </td>
        <td>
            <p class="name">{%=file.name%}</p>
            <strong class="error text-danger"></strong>
        </td>
        <td>
            <p class="size">Processing...</p>
            <div class="progress progress-striped active" role="progressbar" aria-valuemin="0" aria-valuemax="100" aria-valuenow="0"><div class="progress-bar progress-bar-success" style="width:0%;"></div></div>
        </td>
        <td>
            {% if (!i && !o.options.autoUpload) { %}
                <button class="btn btn-primary start" disabled>
                    <i class="fa fa-upload"></i>
                    <span>Inizia</span>
                </button>
            {% } %}
            {% if (!i) { %}
                <button class="btn btn-warning cancel">
                    <i class="fa fa-ban-circle"></i>
                    <span><%= btnAnnulla %></span>
                </button>
            {% } %}
        </td>
    </tr>
{% } %}
</script> 
<!-- The template to display files available for download --> 
<script id="template-download" type="text/x-tmpl">
{% for (var i=0, file; file=o.files[i]; i++) { %}
    <tr class="template-download fade">
        <td>
            <span class="preview">
                {% if (file.thumbnailUrl) { %}
                    <a href="{%=file.url%}" title="{%=file.name%}" download="{%=file.name%}" data-gallery><img src="{%=file.thumbnailUrl%}"></a>
                {% } %}
            </span>
        </td>
        <td>
            <p class="name">
                {% if (file.url) { %}
                    <a href="{%=file.url%}" title="{%=file.name%}" download="{%=file.name%}" {%=file.thumbnailUrl?'data-gallery':''%}>{%=file.name%}</a>
                {% } else { %}
                    <span>{%=file.name%}</span>
                {% } %}
            </p>
            {% if (file.error) { %}
                <div><span class="label label-danger">Error</span> {%=file.error%}</div>
            {% } %}
        </td>
        <td>
            <span class="size">{%=o.formatFileSize(file.size)%}</span>
        </td>
        <td>
            {% if (file.deleteUrl) { %}
			<% If TipoUtente=999 Then %>
                <button class="btn btn-danger delete" data-type="{%=file.deleteType%}" data-url="{%=file.deleteUrl%}"{% if (file.deleteWithCredentials) { %} data-xhr-fields='{"withCredentials":true}'{% } %}>
                    <i class="fa fa-trash"></i>
                    <span><%'= btnCancella %></span>
                </button>
            <% End If %>
    
            {% } else { %}
                <button class="btn btn-warning cancel">
                    <i class="fa fa-ban-circle"></i>
                    <span><%= btnAnnulla %></span>
                </button>
            {% } %}
        </td>
    </tr>
{% } %}
</script> 
<script src="/js/jQuery-File-Upload/js/vendor/jquery.ui.widget.js"></script> 
<script src="/js/jQuery-File-Upload/js/jquery.iframe-transport.js"></script> 

<script src="/js/jQuery-File-Upload/js/tmpl.min.js"></script> 
<script src="/js/jQuery-File-Upload/js/load-image.all.min.js"></script> 
<script src="/js/jQuery-File-Upload/js/canvas-to-blob.min.js"></script> 

<script src="/js/jQuery-File-Upload/js/jquery.fileupload.js"></script> 
<script src="/js/jQuery-File-Upload/js/jquery.fileupload-process.js"></script> 
<script src="/js/jQuery-File-Upload/js/jquery.fileupload-image.js"></script> 
<script src="/js/jQuery-File-Upload/js/jquery.fileupload-validate.js"></script> 
<script src="/js/jQuery-File-Upload/js/jquery.fileupload-ui.js"></script> 
<script src="/js/jQuery-File-Upload/js/main.js"></script>