# Copy-Paste Commands

## Check Project Files

```bash
cd "/Users/asifkalam/Documents/CD Pipeline"
git status
```

## Commit Everything

```bash
git add .
git commit -m "Add cloud infrastructure automation DevOps project"
```

## Connect GitHub Remote

```bash
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
```

If `origin` already exists:

```bash
git remote set-url origin https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
```

## Push

```bash
git push -u origin main
```

## Verify

```bash
git remote -v
git status
```
