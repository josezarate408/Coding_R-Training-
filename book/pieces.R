# Splits every example into its pieces (used by build.py to write "What each piece means").
# Rscript book/pieces.R in.json out.json : [{id, code}] -> [{id, tokens:[{line,kind,text,fn,arg,role}]}]
a <- commandArgs(TRUE); x <- jsonlite::read_json(a[1])
one <- function(code) {
  p <- tryCatch(parse(text = code, keep.source = TRUE), error = function(e) NULL)
  if (is.null(p)) return(list())
  d <- getParseData(p); d <- d[order(d$line1, d$col1), ]; t <- d[d$terminal, ]
  up <- function(id) d$parent[match(id, d$id)]
  kids <- function(id) d[d$parent == id, ]
  # the call that a token sits in, and the argument name in front of it
  call_of <- function(id) { cur <- id; repeat { par <- up(cur); if (length(par) == 0 || is.na(par) || par <= 0) return(c("", ""))
    k <- kids(par); f <- which(k$token == "'('")
    if (length(f) && nrow(k) > 1 && k$token[1] == "expr" && match(cur, k$id) > f[1]) {
      fk <- d[d$parent == k$id[1] & d$token == "SYMBOL_FUNCTION_CALL", "text"]
      if (length(fk)) { i <- match(cur, k$id); arg <- ""; if (i > 2 && k$token[i - 1] == "EQ_SUB") arg <- k$text[i - 2]; if (k$token[i] == "SYMBOL_SUB") arg <- k$text[i]
        return(c(fk[1], arg)) } }
    cur <- par } }
  lapply(seq_len(nrow(t)), function(i) { co <- call_of(t$id[i]); list(line = t$line1[i], kind = t$token[i], text = t$text[i], fn = co[1], arg = co[2]) })
}
out <- lapply(x, function(z) list(id = z$id, tokens = one(z$code)))
jsonlite::write_json(out, a[2], auto_unbox = TRUE)
