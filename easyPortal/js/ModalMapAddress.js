function initMap() {
  var mapDiv = document.getElementById('location-map');
  var geocoder = new google.maps.Geocoder();
  geocoder.geocode( {'address': address}, function(results,status) {

  var map = new google.maps.Map(mapDiv, {
	center: results[0].geometry.location,
	scrollwheel: false,	//disattiva zoom con la rotella del mouse
	mapTypeId: google.maps.MapTypeId.ROADMAP,
	zoom: 16
  });
  
  var marker = new google.maps.Marker({
	position: results[0].geometry.location,
	map: map,
	animation: google.maps.Animation.DROP
  });
  marker.addListener('click', toggleBounce);
  });
  function toggleBounce() {
	if (marker.getAnimation() !== null) {
	  marker.setAnimation(null);
	} else {
	  marker.setAnimation(google.maps.Animation.BOUNCE);
	}
  }
}
