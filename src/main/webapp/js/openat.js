/* 개봉 일시 선택: 24시간제 (날짜 + 시 00~23 + 분) -> hidden input(yyyy-MM-ddTHH:mm) */
var OpenAtPicker = (function () {
    function pad(n) { return (n < 10 ? "0" : "") + n; }

    function select(max, step, extra) {
        var s = document.createElement("select");
        for (var i = 0; i < max; i += step) {
            var o = document.createElement("option");
            o.value = pad(i);
            o.textContent = pad(i);
            s.appendChild(o);
        }
        if (extra !== null && extra % step !== 0) {
            var e = document.createElement("option");
            e.value = pad(extra);
            e.textContent = pad(extra);
            s.appendChild(e);
        }
        return s;
    }

    function init(hidden, holder, minValue) {
        var cur = hidden.value || "";
        var curDate = cur.length >= 16 ? cur.substring(0, 10) : "";
        var curHour = cur.length >= 16 ? parseInt(cur.substring(11, 13), 10) : -1;
        var curMin = cur.length >= 16 ? parseInt(cur.substring(14, 16), 10) : -1;

        var d = document.createElement("input");
        d.type = "date";
        d.className = "op-date";
        if (minValue) { d.min = minValue.substring(0, 10); }
        d.value = curDate;

        var h = select(24, 1, null);
        var m = select(60, 5, curMin >= 0 ? curMin : null);
        h.className = "op-sel";
        m.className = "op-sel";
        if (curHour >= 0) { h.value = pad(curHour); }
        if (curMin >= 0) { m.value = pad(curMin); }

        var colon = document.createElement("span");
        colon.textContent = " : ";
        colon.className = "op-colon";

        function sync() {
            hidden.value = d.value === "" ? "" : d.value + "T" + h.value + ":" + m.value;
        }
        d.onchange = h.onchange = m.onchange = sync;
        holder.appendChild(d);
        holder.appendChild(h);
        holder.appendChild(colon);
        holder.appendChild(m);
        sync();
        return { sync: sync };
    }
    return { init: init };
})();
