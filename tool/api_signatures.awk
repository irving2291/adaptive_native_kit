function flush(){ if(buf!=""){ gsub(/[ \t\r\n]+/," ",buf); gsub(/this\./,"",buf); gsub(/super\.key, ?/,"",buf); gsub(/\{super\.key\}/,"",buf); gsub(/required super\.child/,"required child",buf); gsub(/super\.child/,"child",buf); gsub(/, *\}/,"}",buf); gsub(/, *\]/,"]",buf); gsub(/\( /,"(",buf); gsub(/\{ /,"{",buf); gsub(/\[ /,"[",buf); sub(/^ +/,"",buf);
   # cut initializer list / body
   n=split(buf,ch,""); depth=0; out="";
   for(i=1;i<=n;i++){ c=ch[i]; out=out c; if(c=="("||c=="{"||c=="[") depth++; if(c==")"||c=="}"||c=="]"){ depth--; if(depth==0 && c==")") break } }
   sub(/^const /,"",out); sub(/^static /,"static ",out);
   if (out ~ /^static /) { sub(/^static [^ ]+ /,"",out); sub(/^static [^ ]+<[^>]*> /,"",out); out=cls "." out }
   if (vis==0) print "- `" out "`"; buf=""; vis=0 } }
/^(abstract |final |sealed )*(class|enum|extension) / { match($0,/(class|enum|extension) [A-Za-z0-9]+/); cls=substr($0,RSTART,RLENGTH); sub(/^(class|enum|extension) /,"",cls) }
/@visibleForTesting/ { pendvis=1; next }
/^  (const )?[A-Z][A-Za-z0-9]*(\.[a-z][A-Za-z]*)?\(/ || /^(Future<[^>]*>+|void|Rect\?|List<[^>]*>+) [a-z][A-Za-z]*(<[A-Za-z]*>)?\(/ || /^  static [A-Za-z<>?]+ [a-z][A-Za-z]*\(/ { p=1; buf=""; vis=pendvis }
{ if (!p && $0 !~ /^ *\/\//) pendvis=0 }
p { line=$0; sub(/^ +/,"",line); buf=buf " " line; if ($0 ~ /(\}\)|\]\)|\);|\) *(:|\{|=>)|\) async|^  \}\)|\]\) *\{|^ *\}\) *:)/ || $0 ~ /\) *$/ && buf ~ /^[^{]*\)$/) { p=0; pendvis=0; flush() } }
