
let turn = "X";
let end = false;

let a = document.getElementById("a");
let b = document.getElementById("b");
let c = document.getElementById("c");
let d = document.getElementById("d");
let e = document.getElementById("e");
let f = document.getElementById("f");
let g = document.getElementById("g");
let h = document.getElementById("h");
let i = document.getElementById("i");

let turnText = document.getElementById("turn");
let winText = document.getElementById("win");
let newGame = document.getElementById("new");

a.onclick = function() { move(a); };
b.onclick = function() { move(b); };
c.onclick = function() { move(c); };
d.onclick = function() { move(d); };
e.onclick = function() { move(e); };
f.onclick = function() { move(f); };
g.onclick = function() { move(g); };
h.onclick = function() { move(h); };
i.onclick = function() { move(i); };

function move(cell) {
    if (cell.innerHTML == "" && end == false) {
        cell.innerHTML = turn;

        check();

        if (end == false) {
            if (turn == "X") {
                turn = "O";
            } else {
                turn = "X";
            }

            turnText.innerHTML = "Ход: " + turn;
        }
    }
}

function check() {
    if (a.innerHTML == turn && b.innerHTML == turn && c.innerHTML == turn ||
        d.innerHTML == turn && e.innerHTML == turn && f.innerHTML == turn ||
        g.innerHTML == turn && h.innerHTML == turn && i.innerHTML == turn ||
        a.innerHTML == turn && d.innerHTML == turn && g.innerHTML == turn ||
        b.innerHTML == turn && e.innerHTML == turn && h.innerHTML == turn ||
        c.innerHTML == turn && f.innerHTML == turn && i.innerHTML == turn ||
        a.innerHTML == turn && e.innerHTML == turn && i.innerHTML == turn ||
        c.innerHTML == turn && e.innerHTML == turn && g.innerHTML == turn) {

        winText.innerHTML = "Победил: " + turn;
        end = true;
    }

    if (a.innerHTML != "" && b.innerHTML != "" && c.innerHTML != "" &&
        d.innerHTML != "" && e.innerHTML != "" && f.innerHTML != "" &&
        g.innerHTML != "" && h.innerHTML != "" && i.innerHTML != "" &&
        end == false) {

        winText.innerHTML = "Ничья!";
        end = true;
    }
}

newGame.onclick = function() {
    a.innerHTML = "";
    b.innerHTML = "";
    c.innerHTML = "";
    d.innerHTML = "";
    e.innerHTML = "";
    f.innerHTML = "";
    g.innerHTML = "";
    h.innerHTML = "";
    i.innerHTML = "";

    turn = "X";
    end = false;

    turnText.innerHTML = "Ход: X";
    winText.innerHTML = "";
};
