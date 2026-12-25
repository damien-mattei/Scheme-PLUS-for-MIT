<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for MIT Scheme<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for MIT Scheme is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before MIT Scheme runs or compiles them , they import themselves the libraries of R7RS that
    they use , and Scheme+ must be compiled).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a>.</p>

<h2><u>Version 23.0:</u></h2>
<p>The first version of Scheme+ for MIT Scheme , at the level of the version 23.0 of the six other versions (Racket ,
Guile , Kawa , CHICKEN , Chez Scheme , Gambit) : the libraries of Scheme+ and the parser are translated from the CHICKEN
version , with the same features : infix with operator precedence (Pratt parser) , chained comparisons that evaluate a
middle operand once ({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and slices , def with return ,
overloading , the pragmas CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF , the declaration
<code>(declare-literal op ...)</code> , the type annotation (ANNOTATION-ON) and the loops for , while and do ... while
translated with it into loops with arguments (the pragmas LOOPS-OFF / LOOPS-ON). The programs can also be written with the
sweet-expressions (SRFI 110).</p>
<p>The libraries of Scheme+ are R7RS libraries (define-library) , compiled by the native compiler of MIT Scheme.</p>

<h3>Requirements and build</h3>
<p><b>MIT Scheme 12.1</b> (<a href="https://www.gnu.org/software/mit-scheme/" target="_blank">MIT/GNU Scheme</a> , developed
and tested with the version 12.1 built from its sources , on x86-64 under <b>Linux</b>) , and nothing else : the
procedures of SRFI 25 (arrays) and SRFI 43 , match , and the forms of Racket and Guile that Scheme+ uses are in its
libraries. An other version of MIT Scheme is refused by make : Scheme+ replaces some internal procedures of the version
12.1 (see <a href="#rules">Rules of MIT Scheme</a>) , in the memory of the process that runs it ; the installation of MIT
Scheme is not changed.</p>
<p><b>Scheme+ must be compiled</b>. In the directory of Scheme+ for MIT Scheme :</p>
<pre>
make
</pre>
<p>compiles the libraries of Scheme+ , those of the parser (SRFI-105/) and the reader of SRFI 110 (SRFI-110/kernel.sld)
in the order of their dependencies , in the directory lib/ , in about 1 minute. When mit-scheme is not in the PATH , it is
given the first time : <code>make MIT=/path/to/bin/mit-scheme</code> (the path is kept in the file .mit , used by the
parsers , the tests and the examples). <b>make clean</b> removes the compiled files.</p>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4mit</b> , then interpreted , or compiled (&lt;dir&gt; is
the directory of Scheme+ for MIT Scheme) :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4mit program+.scm &gt; program.scm
</pre>
<p>to interpret it :</p>
<pre>
mit-scheme --quiet --load &lt;dir&gt;/mit/scheme+.scm --load program.scm --eval '(exit 0)' &lt; /dev/null
</pre>
<p>to compile it into program.com , and to run the compiled program , that needs only mit/libraries.scm :</p>
<pre>
mit-scheme --quiet --load &lt;dir&gt;/mit/scheme+.scm --load &lt;dir&gt;/mit/compile.scm \
           --eval '(compile-r7rs "program.scm")' --eval '(exit 0)' &lt; /dev/null
mit-scheme --quiet --load &lt;dir&gt;/mit/libraries.scm --load program.com --eval '(exit 0)' &lt; /dev/null
</pre>
<p>The options of the parser : <b>--verbose</b> , <b>--help</b>. The comments are not copied into the converted file. The
parser gives the same code as the parser of Racket (curly-infix2prefix4racket.rkt) , checked on the 46 programs of Scheme+
in curly infix of its tests , and on their 21 programs with the type annotation , before its final pass for MIT Scheme :
the names given again by (Scheme+) (define , if , do , when , unless , declare) are excluded from (scheme base) , and a
declaration <code>usual-integrations</code> is written (see <a href="#type-annotation">The type annotation</a>).</p>
<p>Example :</p>
<pre>
(import (scheme base) (scheme write) (Scheme+))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>
<p><b>A program imports itself the libraries of R7RS that it uses</b> : <code>(scheme base)</code> , <code>(scheme
write)</code> for display , <code>(scheme inexact)</code> for sqrt , exp , sin ... , <code>(scheme cxr)</code> for caddr ,
<code>(scheme char)</code> , <code>(scheme read)</code> , <code>(scheme case-lambda)</code> ... All the imports are at the
beginning of the program. The other procedures of MIT Scheme are in the library <code>(mit legacy runtime)</code> :
<code>(import (only (mit legacy runtime) pp))</code>.</p>
<p><b>A library of the program</b> (define-library) is converted as a program , in a file lib/NAME.sld for example , and
compiled by <code>(compile-r7rs "lib/NAME.sld")</code> ; MIT Scheme finds it with <code>--eval '(find-scheme-libraries!
"lib/")'</code> , written after the load of mit/scheme+.scm or of mit/libraries.scm. The
<a href="examples/Makefile">Makefile of the examples</a> does it for the library of matrices of the neural network.</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a fixnum ,
v[i] of a vector ... into the operations of MIT Scheme on flonums (flo:+ flo:* flo:sqrt ...) and on integers (int:+ int:*
int:quotient ...) , that the converted program imports. They are compiled inline and they check their arguments : a wrong
type is an error , as in Racket (an exact 3 given for a flonum : « The object 3, passed as the first argument to flonum-multiply, is
not the correct type »). For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x)
  (flo:+ 1.0 (flo:* x (flo:+ 2.0 (flo:* x 3.0)))))
</pre>
<p>A result too large for a fixnum is the exact integer (int:+ , int:* ...) , not an error.</p>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>.</p>
<p><b>The declaration usual-integrations.</b> With or without the annotation , the parser writes at the beginning of the
converted program the declaration of MIT Scheme that lets its compiler write + , car , vector-ref ... inline , and excludes
from it the names that the program defines or overloads , or that it imports from another library :</p>
<pre>
(import (rename (only (mit legacy runtime) declare) (declare mit-declare)))
(mit-declare (usual-integrations +))
</pre>
<p>(declare is the one of Scheme+ , that declares variables.) A library or a program written in Scheme without the parser
needs this declaration too : without it a loop on integers is 3 times slower.</p>
<p>The times of the benchmarks of Scheme+ (<a href="examples/benchmarks">examples/benchmarks</a> , translated from Scheme+
for Racket , <b>examples/benchmarks/run-benchmarks.sh</b>) , compiled , in ms (the median of 3 elapsed times , on one
performance core) , without the annotation and with it (prefix source / infix source) :</p>
<table>
<tr><th></th><th>flonums</th><th>product of matrices</th><th>integers (Syracuse)</th><th>trapezoids</th></tr>
<tr><td>Scheme (without Scheme+)</td><td>1900</td><td>8220</td><td>700</td><td>850</td></tr>
<tr><td>Scheme+ without the annotation</td><td>2260 / 1870</td><td>8250 / 16010</td><td>680 / 1090</td><td>870 / 780</td></tr>
<tr><td>Scheme+ with the annotation</td><td>1200 / 970</td><td>6660 / 6360</td><td>680 / 720</td><td>410 / 400</td></tr>
</table>
<p>All the versions give the same results.</p>

<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for MIT Scheme : SRFI-110/kernel.sld) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4mit , with the same options (--verbose , --help) :</p>
<pre>
&lt;dir&gt;/sweet-infix2prefix4mit program-sweet+.scm &gt; program.scm
</pre>
<p>Example :</p>
<pre>
import (scheme base) (scheme write) (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code> , after the import.
An empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line changes
the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI 105 ,
<code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the read of MIT Scheme. The
parser gives the same code as the one of SRFI 110 for Racket , checked on its 9 programs (and the 7 annotated ones , with
the annotation). The Makefile of examples/ converts the files named *-sweet+.scm with this parser , the other ones with
curly-infix2prefix4mit.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of R7RS and of (Scheme+).</li>
<li>The overloaded operator gets its original from the current binding of its name , or from a library given by its name :
<code>(overload-operator * (scheme base) multiply-matrix-matrix (matrix? matrix?))</code>. A library that overloads an
operator excludes it from its imports and exports it , and the programs that use it exclude it from their other imports
(see <a href="examples/matrix-by-vectors%2B.scm">examples/matrix-by-vectors+.scm</a> and the neural network).</li>
<li><b>There are no keyword arguments.</b> The optional and rest parameters of MIT Scheme , #!optional and #!rest , are
kept by the parser :
<pre>
(import (scheme base) (scheme write) (Scheme+) (only (mit legacy runtime) default-object?))

(define (f a #!optional b)
  (if (default-object? b) (list a) (list a b)))

(display (list (f 1) (f 1 2)))
</pre>
displays <code>((1) (1 2))</code>.</li>
<li>The records are those of R7RS (define-record-type) ; the arrays of SRFI 25 (make-array , shape , array-ref ...) , that
the square brackets read , are given by (Scheme+). The format of Racket and Guile (~a ~s ~% ...) is in
<code>(import (only (Scheme+ mit-names) format))</code>.</li>
<li><code>(/ 1.0 0)</code> is +inf.0 , with and without the annotation (an error in Racket).</li>
<li>MIT Scheme writes the flonums without the useless 0 : <code>7.</code> , <code>.5</code> (Racket : 7.0 , 0.5) , and
write puts a symbol that has an uppercase letter between bars : <code>|Abc|</code>.</li>
<li>No source locations (the converted file is a new file).</li>
</ul>

<h3 id="rules">Rules of MIT Scheme</h3>
<ul>
<li><b>Without the annotation , (- a b c) is a - (b + c) and (/ a b c) is a / (b * c)</b> in MIT Scheme 12.1 , interpreted
and compiled , where R7RS specifies (a - b) - c and (a / b) / c ; {a - b - c} and {a / b / c} are written so by the parser.
With exact numbers the result is the same. With flonums it can differ from the other Schemes , usually by the last digit ,
sometimes more : <code>(/ 1e-200 1e200 1e-200)</code> is 1e-200 , and 0.0 in Racket. {{a - b} - c} gives the result of
R7RS , and so does the annotation.</li>
<li><b>A macro of the program written with syntax-case</b> uses the one of Scheme+ (MIT Scheme has none) :
<pre>
(import (scheme base) (scheme write) (Scheme+) (Scheme+ syntax-case))

(define-syntax add2
  (syntax-case-transformer
    (lambda (stx) (syntax-case stx () ((_ a b) #'(+ a b))))))
</pre></li>
<li><b>(import (only L name)) says nothing when the library L has no such name</b> : the error comes later , « Unbound
variable: name ».</li>
<li>The order of evaluation of the arguments of a call is not specified in R7RS : MIT Scheme evaluates them from the
right in the interpreter , and in a variable order in compiled code.</li>
<li>When an error stops a program , MIT Scheme opens its debugger (« 2 error&gt; ») : with <code>&lt; /dev/null</code> , as
above , it then ends with the exit code 14. Do not pipe the output of mit-scheme into a command that closes it early
(head) : MIT Scheme 12.1 then loops for ever. Write the output in a file.</li>
<li><b>Some defects of MIT Scheme 12.1</b> remain visible in a program : a case-lambda with a clause <code>(a b . r)</code>
after a clause <code>(a b)</code> (write <code>(a b c . r)</code>) ; a program that defines a variable named named-lambda
breaks its own let ; in a macro that defines a macro , a temporary name of the template is confused with the same name
written by the user.</li>
<li><b>The others are corrected in memory</b> by mit/hygiene.scm (loaded by mit/scheme+.scm) and mit/compile.scm : a macro
of a library that uses a name not imported by the program , a program that overloads an imported name , the vectors quoted
by a macro , an endless loop of the compiler on some programs (« Aborting!: out of memory ») , and the sums and products
of more than two terms , that the compiler computed from the right. A continuation takes one value exactly : the return of
Scheme+ gives several ones with values.</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> runs the tests of Scheme+ for CHICKEN translated for MIT Scheme (<b>tests/run-tests.sh</b>) ,
interpreted , then compiled (<b>tests/run-tests.sh --compiled</b>) : 786 checks , all pass in both modes ; the checks of
the hygiene of the macros (tests/hygiene.sh) , of the annotation (tests/annotation.sh) and of the place of the errors of
reading (tests/errors.sh) ; then the test suite of the sweet-expression reader of the
<a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a> (tests/run-sweet-testsuite.scm , 455
tests : in the strict SRFI 105 mode all pass ; one more test is not run , its expected result is not readable by the read
of MIT Scheme ; in the mode of Scheme+ 448 pass , the 7 others are the curly brackets read as infix with precedence , as in
the other versions). The checks of rackunit are counted by the library (tests rackunit) of tests/rackunit.sld , each failed
check is displayed with its expected and actual values.</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted and compiled by <b>make</b> (the <a href="examples/Makefile">Makefile</a> ,
Scheme+ compiled in the parent directory) , or by <b>make examples</b> in the directory of Scheme+ for MIT Scheme : the
converted files , the compiled programs and the compiled library are in output_files_directory/.</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b> (compiled) or <b>make sssdyna-script</b> (interpreted).</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b> (compiled) or <b>make sweet-script</b>.</li>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4mit%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4mit+.scm</a>
: the neural network with N hidden layers and its back propagation , translated from Scheme+ for Racket , with the library
<a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and · overloaded for the matrices , the square
brackets of the matrices overloaded in the library and used by the program) and the type annotation : the network is a
record built by a procedure with named arguments (<code>(make-ReseauRetroPropagation 'nc #(1 2 1) 'nbiter 5000
...)</code>) , its methods are procedures , with a fixed seed (SRFI 27) : the results are the same at each run.
<b>make retro</b> (compiled) or <b>make retro-script</b> (interpreted , more than 10 times slower).</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b> (see
<a href="#type-annotation">The type annotation</a>).</li>
</ul>
  </body>
