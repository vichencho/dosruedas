create index wksp_wsdosrm.drm_ttraslado_tusuario_env on
    wksp_wsdosrm.drm_ttraslado (
        traslado_tusuario_env
    );


-- sqlcl_snapshot {"hash":"df3dcd391c0262108a979f2e3cd9e26917d98915","type":"INDEX","name":"DRM_TTRASLADO_TUSUARIO_ENV","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TTRASLADO_TUSUARIO_ENV</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TTRASLADO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>TRASLADO_TUSUARIO_ENV</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}