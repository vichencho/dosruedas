create index wksp_wsdosrm.drm_tusuario_trol on
    wksp_wsdosrm.drm_tusuario (
        usuario_trol
    );


-- sqlcl_snapshot {"hash":"4cc5e6ae76aa9f86c35b71143eb98488fdcbb576","type":"INDEX","name":"DRM_TUSUARIO_TROL","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TUSUARIO_TROL</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TUSUARIO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>USUARIO_TROL</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}