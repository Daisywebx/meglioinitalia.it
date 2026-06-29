<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title>Test multiselect</title>
<link rel="stylesheet" type="text/css" href="/js/vendor/bootstrap/css/bootstrap.min.css">
<link rel="stylesheet" type="text/css" href="/js/boostrap-multiselect/css/bootstrap-multiselect.min.css">
</head>

<body><div class="container">
<p>http://davidstutz.github.io/bootstrap-multiselect/#configuration-options-enableClickableOptGroups<br>
https://github.com/davidstutz/bootstrap-multiselect
</p>
<select id="example-enableClickableOptGroups" multiple="multiple">
    <optgroup label="Group 1" class="group-1">
        <option value="1-1">Option 1.1</option>
        <option value="1-2" selected="selected">Option 1.2</option>
        <option value="1-3" selected="selected">Option 1.3</option>
    </optgroup>
    <optgroup label="Group 2" class="group-2">
        <option value="2-1">Option 2.1</option>
        <option value="2-2">Option 2.2</option>
        <option value="2-3">Option 2.3</option>
    </optgroup>
</select>

</div>

<script src="/js/jquery/jquery.min.js"></script>
<script src="/js/vendor/bootstrap/js/bootstrap.bundle.min.js"></script>
<script src="/js/boostrap-multiselect/js/bootstrap-multiselect.min.js"></script>

<script type="text/javascript">
	$(document).ready(function() {
		$('#example-enableClickableOptGroups').multiselect({
			enableClickableOptGroups: true,
			enableCollapsibleOptGroups: true,
			enableHTML: false,
			nonSelectedText: 'Scegli una zona'
//			onChange: function(option, checked) {
//				alert(option.length + ' options ' + (checked ? 'selected' : 'deselected'));
//            }
		});
	});
</script>


</body>
</html>
