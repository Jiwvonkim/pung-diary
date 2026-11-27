<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    boolean heroBottle = !"off".equals(request.getParameter("bottle"));
%>
<div id="pixelScene"></div>
<script src="<%= request.getContextPath() %>/js/pixel-scene.js?v=<%= System.currentTimeMillis() %>"></script>
<script>
PixelScene.mount(document.getElementById("pixelScene"), { bottle: <%= heroBottle %> });
</script>
