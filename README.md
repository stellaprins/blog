# Blog

Source for blog built with [Quarto](https://quarto.org/) which gets published to the `gh-pages` branch.

Needs [Quarto](https://quarto.org/docs/get-started/) and [uv](https://docs.astral.sh/uv/).

## How it works

Posts with Python code have their own environment, set by a `pyproject.toml` (including `jupyter`) in the post's folder.

Quarto saves the output of each post's code in `_freeze/` (`freeze: true` in `posts/_metadata.yml`). Building the whole site reuses that output and never runs a post's code.

## Build a post

After changing a post, build it with the post's folder:

```powershell
./build-blog-post.ps1 posts/<post-folder>            # build
./build-blog-post.ps1 posts/<post-folder> -Preview   # build, then preview the site (Ctrl+C to stop)
./build-blog-post.ps1 posts/<post-folder> -Publish   # build, then publish the site if that succeeds
```

This runs the post's code in its environment, after installing any changes to its dependencies. The notebook is built if the post's front matter includes `ipynb` as format.

Commit the updated `_freeze/` files and `uv.lock` with the post. 

Publishing uses `_freeze/`, and `uv.lock` records the exact package versions so the post can be rebuilt with them later.

## Publish

Pushing `main` doesn't update the site. Use `-Publish` above, or `quarto publish gh-pages`, which renders the whole site from `_freeze/` and pushes it to `gh-pages`.

If cells run while publishing (`Cell 1/14...`), a post has no `_freeze/` output yet: build that post first.

## Troubleshooting

- `No module named 'nbformat'`: a post is running with the wrong Python. Build it with `build-blog-post.ps1`.
- `Unable to start Jupyter kernel`: the first import after installing can take about a minute on Windows. Run it again.
- A package imports but is empty (e.g. `pandas has no attribute 'read_csv'`): run `uv sync --reinstall-package <package>` in the post's folder.
