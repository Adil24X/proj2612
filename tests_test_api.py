from app.main import app


def test_health():
    response = app.test_client().get('/health')
    assert response.status_code == 200
    assert response.get_json()['status'] == 'ok'


def test_echo_truncates_input():
    response = app.test_client().post('/api/v1/echo', json={'message': 'x' * 250})
    assert response.status_code == 200
    assert response.get_json()['length'] == 200
