// File con regex di validazione password e mail nel form
// Last edit: Davide 06/12/2023

//var regExp = "(^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&#$^\(\)\/\\_\-.+])[A-Za-z\\d@$!%*?&#$^\(\)\/\\_\-.+]{8,}$)";

var regExp = "(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[^A-Za-z0-9])(?=.{8,})";

var ValidatorsRegExp = {
  pwdRegExp: new RegExp(regExp),
  pwdRegExpNew: new RegExp(regExp),
  emailRegExp: new RegExp(),
};
