using UnityEngine;

public class AccessStuff : MonoBehaviour
{

    private Renderer _sineWave;

    // Start is called once before the first execution of Update after the MonoBehaviour is created
    void Start()
    {
        _sineWave = gameObject.GetComponent<Renderer>();
    }

    // Update is called once per frame
    void Update()
    {
        // Keep shader property editable from the material inspector.
    }
}
