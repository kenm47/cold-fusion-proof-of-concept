component {
    this.name = "TowersOfHanoi";
    this.sessionManagement = true;
    this.sessionTimeout = createTimeSpan(0, 1, 0, 0);

    function onApplicationStart() {
        return true;
    }

    function onSessionStart() {
        return true;
    }
}
