# Flutter portfolio setup

1. Create the project (generates android, ios, web folders):
   flutter create portfolio --platforms=web,android,ios
   cd portfolio
   flutter pub add url_launcher

2. Copy these files into it:
   lib/main.dart        (replace)
   lib/data.dart        (new)
   .github/workflows/deploy.yml   (new folder + file)

3. Run locally:
   flutter run -d chrome        (web)
   flutter run                  (phone)

4. Optional: copy your resume PDF to web/resume.pdf and set kHasResumePdf = true in lib/data.dart.

5. In web/index.html change <title> and add inside <head>:
   <meta name="description" content="Amol Shinde, Flutter Developer in Pune. Android, iOS and Web apps.">
   <meta property="og:title" content="Amol Shinde | Flutter Developer">
   <meta property="og:description" content="Portfolio of Amol Shinde, Flutter Developer in Pune.">

6. Push to GitHub (new repo named portfolio, branch main):
   git init
   git add .
   git commit -m "Flutter portfolio"
   git branch -M main
   git remote add origin https://github.com/Redshadow1297/portfolio.git
   git push -u origin main

7. On GitHub: repo Settings > Pages > Source = GitHub Actions.
   After the workflow finishes your link is:
   https://redshadow1297.github.io/portfolio/

If the repo is named redshadow1297.github.io, change --base-href in deploy.yml to "/".
