function getResourceName() {
    if (typeof window.GetParentResourceName === 'function') {
        return window.GetParentResourceName()
    }
    return 'phone-custom-jquery'
}

async function pingClient() {
    const resource = getResourceName()
    const resp = await fetch(`https://${resource}/custom-apps-jquery:ping`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ t: Date.now() }),
    })
    return resp.json()
}

$(function () {
    $(document).on('click', '#tpl-ping', async () => {
        const out = $('#tpl-out')
        out.text('Loading…')
        try {
            const data = await pingClient()
            out.text(JSON.stringify(data, null, 2))
            if (window.phoneBridgeApi && typeof window.phoneBridgeApi.showToastNotification === 'function') {
                await window.phoneBridgeApi.showToastNotification({
                    title: 'NUI',
                    text: data && data.ok ? 'Ping OK' : 'Ping returned',
                    closeTimeout: 2500,
                })
            }
        } catch (e) {
            out.text(String(e && e.message ? e.message : e))
        }
    })
})
