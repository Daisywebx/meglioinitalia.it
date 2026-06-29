## GitHub Essentials

### Operazioni di routine

Le operazioni usate più spesso sono quelle di push e pull. All'inizio del lavoro è consigliabile eseguire un pull della repository (o repo) per ottenere le eventuali nuove modifiche effettuate dagli altri membri del team:

```
git pull origin main
```

> In questo caso si dà per scontato che il branch dal quale voglio fare il pull sia il "main"

Per caricare dei cambiamenti:

```
git add .
git commit -m "breve messagio di info sulle modifiche"
git push origin nome_branch
```

### Collegarsi ad una nuova repo

Una volta creata una repo da GitHub (possibilmente includendo il file README.md) è necessario collegarsi da locale per poter eseguire operazioni su essa.
> Il file README.md è il file descrittivo della repo o della cartella
  
Gli step iniziali sono:

```
echo "# nome_della_repo" >> README.md
git init
git add .
git commit -m "first commit"
git branch -M main
git remote add origin https://github.com/nome_utente/nome_della_repo.git
git push -u origin main  oppure  git push -f -u origin main (con -f (force) sovrascrivo i dati che ho in remoto ma non in locale)
```

### Collaborare su un'unica repo

Per collaborare è necessario avere prima una copia del che sul quale s'intende lavorare (la repo):

```
git clone https://github.com/nome_utente/nome_della_repo.git
```

Una volta clonata, si possono eseguire le normali operazioni di push e pull.

### Creare/cambiare branch

Quando si vogliono apportare dei cambiamenti alla repo è consigliabile non modificare il branch principale (main) ma crearne uno d'ausilio e lavorare su quello. Questo permette di condividere il lavoro con il proprio team per poi eventualmente fare il merge delle modifiche sul main una volta ottenuta l'approvazione dagli altri membri.

```
git checkout -b nome_branch
git add .
git commit -m "breve messagio di info sulle modifiche"
git push origin nome_branch
```

### Legenda comandi principali

` git add .` - Aggiunge tutte le modifiche effettuate  
  
` git commit -m "messaggio"` - Aggiunge le modifiche alla repo locale e allego un messaggio descrittivo  
   
` git push origin nome_branch` - Invio le modifiche alla repo remota  
  
` git init` - Inizializza la repo locale  
  
` git checkout -b nome_branch` - Mi sposto di branch e ne creo uno nuovo se non esiste  
  
` git branch -M nome_branch` - Imposto il branch principale (solitamente il main)  
  
` git remote add origin https://github.com/nome_utente/nome_della_repo.git` - Aggiungo il riferimento alla repo remota  
  
` git remote rm origin` - Rimuovo il riferimento alla repo remota  
  
` git remote set-url origin https://github.com/nome_utente/nome_della_repo.git` - Aggiorno il riferimento alla repo remota  
  
