# Editing guide

Most updates can be made directly in GitHub. You only need to edit the text file for the page you want to change.

## Make your first edit

1. Open the [website repository](https://github.com/SaraRousta/sararousta.github.io) and select the **Code** tab.
2. Open **src** and choose the file from the table below. Click the **pencil icon** to edit it. If you have write access and are signed in, you can also press **E** on the file page.
3. Make the change and choose **Commit changes**. Write a short note such as “Add a seminar talk.” For a change you want to review first, choose **Create a new branch**, open a pull request, and merge it when ready.
4. Once the changes are on **main**, open **Actions** and look for the latest website run. A green check means it finished. Reload the live page to see the update. If the run failed, open its first failed step. For a dated entry, check the date format and the opening and closing `:::` lines first.

## Find the right file

| What you want to update | File to open |
| --- | --- |
| About and research introduction | [src/index.md](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/index.md) |
| News | [src/news.md](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/news.md) |
| Publications, proceedings, or theses | [src/publications.md](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/publications.md) |
| Teaching | [src/teaching.md](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/teaching.md) |
| Talks | [src/talks.md](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/talks.md) |
| Activities and community work | [src/activities.md](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/activities.md) |
| Links and resources | [src/links.md](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/links.md) |
| Sidebar, email, photo, CV link, or colour theme | [src/profile.yaml](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/profile.yaml) |
| This guide | [src/editing.md](https://github.com/SaraRousta/sararousta.github.io/blob/main/src/editing.md) |

## About, Activities, and Links

Leave a blank line between paragraphs. Use `## Heading` for a new section and `- Item` for bullets. Write links as `[Link text](https://example.org/)`. On **Links**, you can give a resource a heading of its own with `### [Resource name](https://example.org/)` and write a description underneath.

For maths, use `$x^2$` inline or put `$$x^2 + y^2 = z^2$$` on a line of its own.

## News

Copy this block into `src/news.md`. Change the identifier after `#`, the date, and the announcement. Keep identifiers unique so links directly to the entry keep working.

```markdown
::: {#example-seminar .news-entry date="2027-03-15" label="March 2027"}
Write your news here. You can add [a link](https://example.org/).

You can also add another paragraph.
:::
```

The `date` sorts the entry and must be a valid calendar date in `YYYY-MM-DD` format. The optional `label` changes the printed date. Leave it out to show the full date. News shows the newest five entries first, and visitors can open or close older entries five at a time.

## Publications, proceedings, and theses

Copy this block under the appropriate heading. For a thesis use `institution` in place of `venue`. You can remove the `files` lines if there is no supplementary link. Put quotation marks around titles and URLs, and keep the indentation under `files`.

~~~~markdown
```yaml {.paper}
title: "Title of the work"
authors: "Author One and Author Two"
venue: "Journal or proceedings name"
year: "March 2027"
url: "https://example.org/paper"
files:
  - text: "Supplementary material"
    src: "https://example.org/material"
```
~~~~

Publications appear in the order you put them in the file. The paper title links to `url` when you include it.

## Teaching and Talks

Copy the teaching block into `src/teaching.md` and the talk block into `src/talks.md`. Both files sort entries by date. The optional `label` displays the term or month you want readers to see. For a repeated course or talk, copy the whole block and give the new entry its own date.

```markdown
::: {.course date="2027-09-01" label="Sep–Nov 2027"}
## Course title

University · Teaching assistant

One sentence about your responsibilities.
:::

::: {.talk date="2027-10-15" label="October 2027"}
## Talk title

Seminar name · University or city

[Slides](/files/slides.pdf)
:::
```

Delete the slides line if there is no file to share. For a linked title, use `## [Talk title](https://example.org/talk)`.

## Sidebar, CV, and uploads

- In `src/profile.yaml`, edit `shortbio` for your role, `affiliation` for your institution, and `email` for your public address. One edit updates the sidebar on every page.
- To replace the CV, open **website → files** in GitHub, choose **Add file → Upload files**, and upload your public PDF as `Sara-Rousta-CV.pdf`. If you change the filename, update `cv-url` in `src/profile.yaml` too. Use the public copy you intend visitors to download.
- To add a photo or other image, upload it to **website → img** and add `![Description of the image](/img/example.jpg)` where you want it to appear. For the sidebar portrait, update `picture` and `picture-alt` in `src/profile.yaml`.
- The current theme uses `dark-by-default: true`. Remove that line to follow visitors’ colour preferences, or set `disable-dark-mode: true` for a light-only site.

## How the site works

- **Content** lives in `src/`. The Markdown files hold each page’s text, and `src/profile.yaml` controls the shared sidebar.
- **Page layout** comes from `pandoc/template.html4`. Pandoc combines it with each page’s content. The Lua files in `pandoc/` sort dated entries and format publications.
- **Appearance** comes from `website/style.css` and `website/dark.css`. The **Show more** and **Show less** buttons on News use `website/news.js`.
- **Publishing** uses `Makefile` to build the HTML. The workflow in `.github/workflows/webpage.yaml` runs that build and publishes the result when changes reach `main`.

## Local preview

With Pandoc 3.2 and Make installed, run the following from the repository folder:

```sh
make
python3 -m http.server 8000 --directory website
```

Open [the local preview](http://localhost:8000/). The GitHub Actions workflow runs the same build with Pandoc 3.2. In the repository’s **Settings → Pages**, the publishing source should be **GitHub Actions**.
