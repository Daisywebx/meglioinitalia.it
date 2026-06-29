<script>
Dropzone.options.myAwesomeDropzone = {
  paramName: "file", // The name that will be used to transfer the file
  maxFilesize: <%= MaxImgSize/1024/1024 %>, // MB
  acceptedFiles: 'image/*',
  init: function(){
      var th = this;
      this.on('queuecomplete', function(){
//          setTimeout(function(){
//              th.removeAllFiles();
//          },5000);
		  location.reload();
      })
  },
  //init: function () {
//        var totalFiles = 0,
//            completeFiles = 0;
//        this.on("addedfile", function (file) {
//            totalFiles += 1;
//        });
//        this.on("removed file", function (file) {
//            totalFiles -= 1;
//        });
//        this.on("complete", function (file) {
//            completeFiles += 1;
//            if (completeFiles === totalFiles) {
//                location.reload();
//            }
//        });
//    }
};
</script>