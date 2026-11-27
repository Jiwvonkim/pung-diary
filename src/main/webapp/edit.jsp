<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, dao.CapsuleDAO, dto.CapsuleDTO, dto.CapsuleFileDTO, dto.UserDTO, util.HtmlUtil" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    if (me == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<%@ include file="header.jsp" %>
<%
    String idText = (String) request.getAttribute("editId");
    if (idText == null) {
        idText = request.getParameter("id");
    }
    int editId = 0;
    try {
        editId = Integer.parseInt(idText);
    } catch (NumberFormatException e) {
        editId = 0;
    }

    CapsuleDAO editDao = new CapsuleDAO();
    CapsuleDTO editCap = (editId > 0) ? editDao.findById(editId) : null;

    String editState = "none";
    List<CapsuleFileDTO> editFiles = null;
    if (editCap != null && editCap.getOwnerId() == me.getId()) {
        if (editCap.isEditable()) {
            editState = "ok";
            editFiles = editDao.findFiles(editId);
        } else {
            editState = "locked";
        }
    }
    pageContext.setAttribute("editState", editState);

    String enteredTitle = (String) request.getAttribute("enteredTitle");
    String enteredContent = (String) request.getAttribute("enteredContent");
    String enteredOpenAt = (String) request.getAttribute("enteredOpenAt");
    boolean isDiary = false;
    int existingCount = 0;
    String minOpenAt = java.time.LocalDateTime.now().plusMinutes(1)
            .format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm"));

    if ("ok".equals(editState)) {
        isDiary = editCap.isDiary();
        existingCount = editFiles.size();
        if (enteredTitle == null) {
            enteredTitle = editCap.getTitle();
        }
        if (enteredContent == null) {
            enteredContent = isDiary ? editCap.getContent() : "";
        }
        if (enteredOpenAt == null && !isDiary) {
            enteredOpenAt = editCap.getOpenAt().toLocalDateTime()
                    .format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm"));
        }
        pageContext.setAttribute("editFiles", editFiles);
    }
%>
<c:choose>
    <c:when test="${editState == 'none'}">
        <p class="error"><fmt:message key="view.notfound" /></p>
        <p><a href="<%= ctx %>/list.jsp" class="btn btn-back"><fmt:message key="view.back" /></a></p>
    </c:when>
    <c:when test="${editState == 'locked'}">
        <p class="error"><fmt:message key="edit.notallowed" /></p>
        <p><a href="<%= ctx %>/list.jsp" class="btn btn-back"><fmt:message key="view.back" /></a></p>
    </c:when>
    <c:otherwise>
        <h2><fmt:message key="edit.title" /></h2>
        <c:if test="${not empty errorKey}">
            <p class="error"><fmt:message key="${errorKey}" /></p>
        </c:if>
        <form id="editForm" action="editProc.jsp" method="post" enctype="multipart/form-data" onsubmit="return validateEdit(this);">
            <input type="hidden" name="id" value="<%= editId %>">
            <label><fmt:message key="write.field.title" />
                <input type="text" name="title" maxlength="200" value="<%= HtmlUtil.escape(enteredTitle) %>">
            </label>
            <label><fmt:message key="write.field.content" />
                <textarea name="content" rows="8"><%= HtmlUtil.escape(enteredContent) %></textarea>
            </label>
            <% if (!isDiary) { %>
            <p class="hint"><fmt:message key="edit.content.keep" /></p>
            <% } %>
            <% if (!isDiary) { %>
            <label><fmt:message key="write.field.openAt" />
                <input type="hidden" name="openAt" value="<%= HtmlUtil.escape(enteredOpenAt) %>">
                <span class="openat-picker" id="openAtPicker"></span>
            </label>
            <% } %>
            <p><strong><fmt:message key="edit.field.files.keep" /></strong></p>
            <c:choose>
                <c:when test="${empty editFiles}">
                    <p><fmt:message key="edit.nofiles" /></p>
                </c:when>
                <c:otherwise>
                    <c:forEach var="ef" items="${editFiles}">
                        <label class="inline">
                            <input type="checkbox" name="delFile" value="${ef.id}">
                            <c:out value="${ef.originalName}" />
                            (<fmt:formatNumber value="${ef.fileSize / 1024}" maxFractionDigits="1" /> KB)
                        </label>
                        <br>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
            <label><fmt:message key="edit.field.files.add" />
                <input type="file" name="file1">
                <input type="file" name="file2">
                <input type="file" name="file3">
            </label>
            <button type="submit"><fmt:message key="edit.submit" /></button>
            <a href="<%= ctx %>/view.jsp?id=<%= editId %>" class="btn btn-back"><fmt:message key="edit.cancel" /></a>
        </form>
        <script src="<%= ctx %>/js/openat.js?v=<%= System.currentTimeMillis() %>"></script>
        <script>
        OpenAtPicker.init(document.getElementById("editForm").openAt, document.getElementById("openAtPicker"), "<%= minOpenAt %>");
        </script>
        <script>
        var MSG = {
            title: "<fmt:message key='write.error.title' />",
            content: "<fmt:message key='write.error.content' />",
            openAt: "<fmt:message key='write.error.openAt' />",
            past: "<fmt:message key='write.error.openAt.past' />",
            filesize: "<fmt:message key='write.error.filesize' />",
            filecount: "<fmt:message key='edit.error.filecount' />"
        };
        var MAX_FILE = 10 * 1024 * 1024;
        var IS_DIARY = <%= isDiary %>;
        var EXISTING_COUNT = <%= existingCount %>;

        function validateEdit(f) {
            var title = f.title.value.trim();
            if (title.length < 1 || title.length > 200) {
                alert(MSG.title);
                f.title.focus();
                return false;
            }
            if (f.content.value.length > 5000) {
                alert(MSG.content);
                f.content.focus();
                return false;
            }
            if (!IS_DIARY) {
                if (f.openAt.value === "") {
                    alert(MSG.openAt);
                    f.openAt.focus();
                    return false;
                }
                if (new Date(f.openAt.value).getTime() <= Date.now()) {
                    alert(MSG.past);
                    f.openAt.focus();
                    return false;
                }
            }
            var removed = f.querySelectorAll('input[name="delFile"]:checked').length;
            var added = 0;
            var names = ["file1", "file2", "file3"];
            for (var i = 0; i < names.length; i++) {
                var input = f[names[i]];
                if (input.files.length > 0) {
                    added++;
                    if (input.files[0].size > MAX_FILE) {
                        alert(MSG.filesize);
                        return false;
                    }
                }
            }
            if (EXISTING_COUNT - removed + added > 3) {
                alert(MSG.filecount);
                return false;
            }
            return true;
        }
        </script>
    </c:otherwise>
</c:choose>
<%@ include file="footer.jsp" %>
