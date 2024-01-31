<!DOCTYPE html>
<!--[if lt IE 7]>      <html class="no-js lt-ie9 lt-ie8 lt-ie7"> <![endif]-->
<!--[if IE 7]>         <html class="no-js lt-ie9 lt-ie8"> <![endif]-->
<!--[if IE 8]>         <html class="no-js lt-ie9"> <![endif]-->
<!--[if gt IE 8]>      <html class="no-js"> <!--<![endif]-->
<html>

<head>
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <title></title>
    <meta name="description" content="">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" href="">
</head>

<body style="background: #0e5c77">

    <!--[if lt IE 7]>
            <p class="browsehappy">You are using an <strong>outdated</strong> browser. Please <a href="#">upgrade your browser</a> to improve your experience.</p>
        <![endif]-->
    <div style="width:100%; text-align: center; margin-top: 50px; margin-bottom: 50px;">
        <img src="../assets/img/LogoMII.png" style="width:70%; max-width: 400px">
    </div>


    <div style="width: 90%;  margin: 0;position: absolute;  top: 50%;  left: 50%;  transform: translate(-50%, -50%);  padding: 20px; background: #ffffff;border: 1px solid transparent; border-radius: 10px;">
        <h2 style="padding-bottom: 30px; margin:0 auto; width: fit-content; color: red; font-weight: bold">Errore</h2>
        <p style="width: fit-content;margin: 0 auto; font-size: 18px; text-align: center;" for="">Errore nella validazione della richiesta.</p>
    </div>

    <!--     <form onSubmit="return confirmForm(this);" action="reset-password.php" method="POST" style="width: 90%; margin:0; position: absolute; top:50%; left: 50%; transform: translate(-50%, -50%); padding: 20px; padding-bottom: 40px; padding-top: 30px; background: #ffffff; border: 1px solid transparent; border-radius: 10px;">
        <h3 style="padding-bottom: 30px; margin:0 auto; width: fit-content;">Recupero password</h3>
        <input type="hidden" name="selector" value="<?php echo $selector; ?>">
        <input type="hidden" name="validator" value="<?php echo $validator; ?>">
        <div class="mb-3">
            <label for="password" class="form-label">Nuova password</label>
            <input type="password" class="form-control" id="newPassword" name="newPassword" placeholder="Inserisci una nuova password..." autocomplete="off" required>
            <div id="invalid-feedback-newPwd" class="invalid-feedback">
                Password non valida
            </div>
        </div>
        <div class="mb-3">
            <label for="password-repeat" class="form-label">Conferma password</label>
            <input type="password" class="form-control" id="newPasswordRepeat" name="newPasswordRepeat" placeholder="Ripeti la nuova password..." autocomplete="off" required>
            <div id="invalid-feedback-newPwdRepeat" class="invalid-feedback">
                Le password devono essere uguali
            </div>
        </div>
        <button type="submit" class="btn btn-dark" style="width: 100%; margin-top: 30px;" name="reset-password-submit">Resetta la password</button>
    </form> -->
    <script src="https://ajax.googleapis.com/ajax/libs/jquery/3.5.1/jquery.min.js"></script>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.2.0-beta1/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-0evHe/X+R7YkIZDRvuzKMRqM+OrBnVFBL6DOitfPri4tjfHxaWutUpFmBp4vmVor" crossorigin="anonymous">
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.2.0-beta1/dist/js/bootstrap.bundle.min.js" integrity="sha384-pprn3073KE6tl6bjs2QrFaJGz5/SUsLqktiwsUTF55Jfv3qYSDhgCecCxMW52nD2" crossorigin="anonymous"></script>
    <script src="validators.js"></script>
    <script src="validate.js"></script>

</body>

</html>