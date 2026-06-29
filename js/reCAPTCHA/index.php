<?php
//$config = require('config.php'); // //configuraz manuale
require_once $_SERVER['DOCUMENT_ROOT'] . "/easyAdmin-php/init.php";
?>

<!DOCTYPE html>
<!--[if lt IE 7]>      <html class="no-js lt-ie9 lt-ie8 lt-ie7"> <![endif]-->
<!--[if IE 7]>         <html class="no-js lt-ie9 lt-ie8"> <![endif]-->
<!--[if IE 8]>         <html class="no-js lt-ie9"> <![endif]-->
<!--[if gt IE 8]>      <html class="no-js"> <!--<![endif]-->
<html>

<head>
  <meta charset="utf-8" />
  <meta http-equiv="X-UA-Compatible" content="IE=edge" />
  <title></title>
  <meta name="description" content="" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <link rel="stylesheet" href="" />
</head>



<body>
  <div class="container">
  <!--[if lt IE 7]>
      <p class="browsehappy">
        You are using an <strong>outdated</strong> browser. Please
        <a href="#">upgrade your browser</a> to improve your experience.
      </p>
    <![endif]-->
  <form class="needs-validation" action="/easyAdmin/login.asp" method="POST" novalidate>
    <div class="mb-3">
      <label for="exampleInputEmail1" class="form-label">Email address</label>
      <input type="email" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp" placeholder="" value="" required />
      <div class="invalid-feedback">Email address required</div>
      <div id="emailHelp" class="form-text">
        We'll never share your email with anyone else.
      </div>
    </div>
    <div class="mb-3">
      <label for="exampleInputPassword1" class="form-label">Password</label>
      <input type="password" class="form-control" id="exampleInputPassword1" autocomplete="on" placeholder="" value="" required />
      <div class="invalid-feedback">Password date required</div>
    </div>
   
    <div class="form-group privacy-cont"> 
      <label class="checkbox-cont">
        <input name="PresaVisione" id="PresaVisione" type="checkbox" value="True" required>
        <span class="checkmark"></span> &nbsp;Inviando questo form, dichiaro di aver letto e accettato la Privacy Policy e le condizioni d'uso del sito pragaviaggi.it. <a data-fancybox="" title="Privacy Policy" rel="noopener" class="fancyboxIframe" data-type="iframe" data-src="/easyPages/PagePopUp.asp?pageid=28&amp;pop=1" href="javascript:;" target="_blank">Leggi tutto</a></label>
        <div class="invalid-feedback">Occorre la privacy</div>
    </div>

    <button type="submit" class="btn btn-primary btn-lg">Submit</button>

  </form>


  <form class="needs-validation" action="reCaptchaValidate.php" method="POST" style="margin-top: 100px;" novalidate>
    <div class="mb-3">
      <label for="exampleInputEmail1" class="form-label">Email address</label>
      <input type="email" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp" placeholder="" value="" required />
      <div class="invalid-feedback">Email address required</div>
      <div id="emailHelp" class="form-text">
        We'll never share your email with anyone else.
      </div>
    </div>
    <div class="mb-3">
      <label for="exampleInputPassword1" class="form-label">Password</label>
      <input type="password" class="form-control" id="exampleInputPassword1" autocomplete="on" placeholder="" value="" required>
      <div class="invalid-feedback">Password date required</div>
    </div>

    <div class="form-check privacy-cont">
        <input name="PresaVisione"  type="checkbox" value="True" required><label class="checkbox-cont">
        <span class="checkmark"></span> &nbsp;Inviando questo form, dichiaro di aver letto e accettato la Privacy Policy e le condizioni d'uso del sito pragaviaggi.it. <a data-fancybox="" title="Privacy Policy" rel="noopener" class="fancyboxIframe" data-type="iframe" data-src="/easyPages/PagePopUp.asp?pageid=28&amp;pop=1" href="javascript:;" target="_blank">Leggi tutto</a></label>
        <div class="invalid-feedback">Occorre la privacy</div>
    </div>

    <div class="form-check">
      <input class="form-check-input" type="checkbox" value="" id="invalidCheck" required>
      <label class="form-check-label" for="invalidCheck">
        Agree to terms and conditions
      </label>
      <div class="invalid-feedback">
        You must agree before submitting.
      </div>
    </div>



    <button type="submit" class="btn btn-primary btn-lg">Submit</button>
  </form>
  </div>
  <script type="text/javascript">
    // Variabile condivisibile anche in file esterni
    let client_key = "<?= $cnfSito['recaptcha_public_key']; ?>";
  </script>

  <script src="https://www.google.com/recaptcha/api.js?render=<?= $cnfSito['recaptcha_public_key']; ?>"></script>
  <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.5.1/jquery.min.js"></script>

  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.2.0-beta1/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-0evHe/X+R7YkIZDRvuzKMRqM+OrBnVFBL6DOitfPri4tjfHxaWutUpFmBp4vmVor" crossorigin="anonymous" />

  <script src="validation.js"></script>

</body>

</html>