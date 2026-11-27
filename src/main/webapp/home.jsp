<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList, java.util.Calendar, java.util.GregorianCalendar, java.util.HashMap, java.util.List, java.util.Map, dao.CapsuleDAO, dto.CapsuleDTO, dto.UserDTO" %>
<%!
    private String iconFile(CapsuleDTO entry) {
        String s = entry.getStatus();
        if ("diary".equals(s)) return "pencil-s.png";
        if ("opened".equals(s)) return "cap-opened.png";
        return "cap-sealed.png";
    }

    private int rank(String status) {
        if ("openable".equals(status)) return 4;
        if ("sealed".equals(status)) return 3;
        if ("opened".equals(status)) return 2;
        return 1;
    }

    private String cellClass(String status) {
        if ("openable".equals(status)) return "r";
        if ("sealed".equals(status)) return "s";
        if ("opened".equals(status)) return "o";
        return "k";
    }
%>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    if (me == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<%@ include file="header.jsp" %>
<fmt:message var="wdText" key="home.weekdays" />
<%
    Calendar now = Calendar.getInstance();
    int todayY = now.get(Calendar.YEAR);
    int todayM = now.get(Calendar.MONTH) + 1;
    int todayD = now.get(Calendar.DAY_OF_MONTH);

    int year = todayY;
    int month = todayM;
    try {
        year = Integer.parseInt(request.getParameter("y"));
        month = Integer.parseInt(request.getParameter("m"));
    } catch (NumberFormatException e) {
        year = todayY;
        month = todayM;
    }
    if (year < 2000 || year > 2100 || month < 1 || month > 12) {
        year = todayY;
        month = todayM;
    }

    GregorianCalendar first = new GregorianCalendar(year, month - 1, 1);
    int startDow = first.get(Calendar.DAY_OF_WEEK) - 1;
    int daysInMonth = first.getActualMaximum(Calendar.DAY_OF_MONTH);

    int selDay = 0;
    try {
        selDay = Integer.parseInt(request.getParameter("d"));
    } catch (NumberFormatException e) {
        selDay = 0;
    }
    if (selDay < 1 || selDay > daysInMonth) {
        selDay = (year == todayY && month == todayM) ? todayD : 1;
    }

    Map<Integer, List<CapsuleDTO>> byDay = new HashMap<Integer, List<CapsuleDTO>>();
    int cntSealed = 0;
    int cntOpenable = 0;
    int cntOpened = 0;
    int cntDiary = 0;
    for (CapsuleDTO entry : new CapsuleDAO().findByOwner(me.getId())) {
        String st = entry.getStatus();
        if ("sealed".equals(st)) cntSealed++;
        else if ("openable".equals(st)) cntOpenable++;
        else if ("opened".equals(st)) cntOpened++;
        else cntDiary++;

        java.sql.Timestamp when = entry.isDiary() ? entry.getCreatedAt() : entry.getOpenAt();
        if (when == null) {
            continue;
        }
        Calendar c = Calendar.getInstance();
        c.setTime(when);
        if (c.get(Calendar.YEAR) == year && c.get(Calendar.MONTH) + 1 == month) {
            int day = c.get(Calendar.DAY_OF_MONTH);
            if (!byDay.containsKey(day)) {
                byDay.put(day, new ArrayList<CapsuleDTO>());
            }
            byDay.get(day).add(entry);
        }
    }

    int prevY = (month == 1) ? year - 1 : year;
    int prevM = (month == 1) ? 12 : month - 1;
    int nextY = (month == 12) ? year + 1 : year;
    int nextM = (month == 12) ? 1 : month + 1;
    String[] wd = String.valueOf(pageContext.getAttribute("wdText")).split(",");

    List<CapsuleDTO> dayList = byDay.containsKey(selDay) ? byDay.get(selDay) : new ArrayList<CapsuleDTO>();
    pageContext.setAttribute("dayList", dayList);
    pageContext.setAttribute("yStr", String.valueOf(year));
    pageContext.setAttribute("mStr", String.valueOf(month));
    pageContext.setAttribute("dStr", String.valueOf(selDay));
    pageContext.setAttribute("cntSealed", cntSealed);
    pageContext.setAttribute("cntOpenable", cntOpenable);
    pageContext.setAttribute("cntOpened", cntOpened);
    pageContext.setAttribute("cntDiary", cntDiary);
%>
<div class="home-cols">
    <div class="home-cal">
        <div class="cal-nav">
            <a class="cal-btn" href="<%= ctx %>/home.jsp?y=<%= prevY %>&m=<%= prevM %>" title="<fmt:message key='home.prev' />">&lt;</a>
            <span class="cal-title"><fmt:message key="home.month"><fmt:param value="${yStr}" /><fmt:param value="${mStr}" /></fmt:message></span>
            <a class="cal-btn" href="<%= ctx %>/home.jsp?y=<%= nextY %>&m=<%= nextM %>" title="<fmt:message key='home.next' />">&gt;</a>
        </div>
        <div class="cal-grid">
            <% for (int i = 0; i < 7; i++) { %><div class="cal-wd"><%= i < wd.length ? wd[i].trim() : "" %></div><% } %>
            <% for (int i = 0; i < startDow; i++) { %><div></div><% } %>
            <%
                for (int d = 1; d <= daysInMonth; d++) {
                    List<CapsuleDTO> items = byDay.get(d);
                    String cls = "day";
                    String icon = null;
                    if (items != null) {
                        CapsuleDTO top = items.get(0);
                        for (CapsuleDTO it : items) {
                            if (rank(it.getStatus()) > rank(top.getStatus())) {
                                top = it;
                            }
                        }
                        cls += " " + cellClass(top.getStatus());
                        icon = iconFile(top);
                    }
                    if (year == todayY && month == todayM && d == todayD) {
                        cls += " today";
                    }
                    if (d == selDay) {
                        cls += " sel";
                    }
            %>
            <a class="<%= cls %>" href="<%= ctx %>/home.jsp?y=<%= year %>&m=<%= month %>&d=<%= d %>">
                <span class="dn"><%= d %></span>
                <% if (icon != null) { %><img src="<%= ctx %>/img/<%= icon %>" alt=""><% } %>
            </a>
            <% } %>
        </div>
        <div class="cal-legend">
            <span style="--c:#D3EAF7"><fmt:message key="list.status.sealed" /></span>
            <span style="--c:#F6DEAD"><fmt:message key="list.status.openable" /></span>
            <span style="--c:#9ED2F2"><fmt:message key="list.status.opened" /></span>
            <span style="--c:#FFFFFF"><fmt:message key="list.status.diary" /></span>
        </div>
    </div>
    <div class="home-side">
        <jsp:include page="hero.jsp" />
        <div class="day-panel">
            <h3><fmt:message key="home.day"><fmt:param value="${mStr}" /><fmt:param value="${dStr}" /></fmt:message></h3>
            <c:choose>
                <c:when test="${empty dayList}">
                    <p><fmt:message key="home.empty" /></p>
                    <p><a class="btn btn-main" href="<%= ctx %>/write.jsp"><fmt:message key="nav.write" /></a></p>
                </c:when>
                <c:otherwise>
                    <c:forEach var="cap" items="${dayList}">
                        <div class="day-item">
                            <c:choose>
                                <c:when test="${cap.status == 'diary'}"><img src="<%= ctx %>/img/pencil-s.png" alt=""></c:when>
                                <c:when test="${cap.status == 'opened'}"><img src="<%= ctx %>/img/cap-opened.png" alt=""></c:when>
                                <c:otherwise><img src="<%= ctx %>/img/cap-sealed.png" alt=""></c:otherwise>
                            </c:choose>
                            <a href="<%= ctx %>/view.jsp?id=${cap.id}"><c:out value="${cap.title}" /></a>
                            <span class="day-tag">
                                <c:choose>
                                    <c:when test="${cap.status == 'sealed'}"><fmt:message key="list.status.sealed" /></c:when>
                                    <c:when test="${cap.status == 'openable'}"><fmt:message key="list.status.openable" /></c:when>
                                    <c:when test="${cap.status == 'opened'}"><fmt:message key="list.status.opened" /></c:when>
                                    <c:otherwise><fmt:message key="list.status.diary" /></c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>
        <div class="stat-row">
            <div><b>${cntSealed}</b><fmt:message key="list.status.sealed" /></div>
            <div><b>${cntOpenable}</b><fmt:message key="list.status.openable" /></div>
            <div><b>${cntOpened}</b><fmt:message key="list.status.opened" /></div>
            <div><b>${cntDiary}</b><fmt:message key="list.status.diary" /></div>
        </div>
    </div>
</div>
<%@ include file="footer.jsp" %>
