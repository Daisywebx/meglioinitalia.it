
var k=0;
var i=0;

// Funzione per permuta del testo
function swapFromText(text, type, lingua, nomeCampo) {

    var title = document.getElementById(nomeCampo + lingua);
    var desc = document.getElementById(nomeCampo + lingua);

    // Se titolo o descrizione sono vuoti, imposto il valore (tenuto per precauzione)
    if (type == 'Title' && title.value == "") {
      var splittedT = text.split("|");
      initValT = splittedT.toString().replace(/,/g, "|");
      title.value = initValT;
    } else if (type == "Description" && desc.value == "") {
      var splittedD = text.split("|");
      initValD = splittedD.toString().replace(/,/g, "|");
      desc.value = initValD;
    }
    // Impostato il valore iniziale, eseguo la permuta degli elementi di titolo o descrizione
    else if (type == "Title" && title.value != "") {
        titleVal = title.value;
        // Creo l'array splittando la stringa con |
        var aT = titleVal.split("|");

        //Rimuovo spazi prima e dopo ogni stringa nell'array per evitare errori con le spaziature
        for(cnT=0; cnT<aT.length; cnT++){
            aT[cnT] = aT[cnT].trim();
        }

        // Se giungo all'ultimo elemento dell'array ricomincio da capo
        if (k == aT.length - 1) k = 0;
  
        // Permuta 
        nT = k + 1;
        xT = aT[k];
        aT[k] = aT[nT];
        aT[nT] = xT;
  
        tT = aT.toString().replace(/,/g, " | ");
        title.value = tT;
        k++;
    } else if (type == "Description" && desc.value != "") {
        descVal = desc.value;
  
        // Creo l'array splittando la stringa con |
        var aD = descVal.split("|");
        
        //Rimuovo spazi prima e dopo ogni stringa nell'array per evitare errori con le spaziature
        for(cnD=0; cnD<aD.length; cnD++){
            aD[cnD] = aD[cnD].trim();
        }

        // Rimuovo il primo elemento per poi reinserirlo come primo nell'array in quanto deve rimanere tale
        s = aD.shift();
  
        // Se giungo all'ultimo elemento dell'array ricomincio da capo
        if (i == aD.length - 1) i = 0;
  
        // Permuta
        nD = i + 1;
        xD = aD[i];
        aD[i] = aD[nD];
        aD[nD] = xD;
  
        // Reinserisco il primo elemento
        aD.unshift(s);
  
        tD = aD.toString().replace(/,/g, " | ");
        desc.value = tD;
        i++;
    }
  }