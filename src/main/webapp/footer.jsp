<%@ page pageEncoding="UTF-8" %>
</main>
<footer>
    <jsp:include page="/visitor.jsp">
        <jsp:param name="count" value='<%= application.getAttribute("visitorCount") %>' />
        <jsp:param name="lang" value="${lang}" />
    </jsp:include>
    <div>© <fmt:message key="app.title" /> - 김지원</div>
</footer>
</body>
</html>