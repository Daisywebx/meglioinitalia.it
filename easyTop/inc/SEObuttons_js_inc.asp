<% If tokenSEO<>"" Then %> 
$(".btn-SEO1").click(function(){
	var presetNome = $( "#SEOpreset" ).val();
	$.post('<%= URLdbase %>', {
		'apitoken': '<%= tokenSEO %>',
		'qty': 1, //numero stringhe seo
		'tables': [<%= cnfSEO1Tables %>],
		'preset': presetNome + '.json'
		}, null, 'text').done(function(data) {
		//$('p#SEOesito').html(data);
		$('#keywords<%= langarea %>').val(data);
		var c = data.lenght;
		}).fail(function(xhr, status, error) {
		console.log(xhr, error.statusText, error.statusCode);
		$('p#SEOesito').text('Si è verificato un errore nella generazione della stringa!');
	});
});
$(".btn-SEO2").click(function(){
	var presetNome = $( "#SEOpreset" ).val();
	$.post('<%= URLdbase %>', {
		'apitoken': '<%= tokenSEO %>',
		'qty': 1, //numero stringhe seo
		'tables': [<%= cnfSEO2Tables %>],
		'preset': presetNome + '.json'
		}, null, 'text').done(function(data) {
		//$('p#SEOesito').html(data);
		$('#keywords<%= langarea %>').val(data);
		var c = data.lenght;
		}).fail(function(xhr, status, error) {
		console.log(xhr, error.statusText, error.statusCode);
		$('p#SEOesito').text('Si è verificato un errore nella generazione della stringa!');
	});
});
<% End If %>