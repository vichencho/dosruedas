create index wksp_wsdosrm.drm_ttraslado_tinvent_rec on
    wksp_wsdosrm.drm_ttraslado (
        traslado_tinvent_rec
    );


-- sqlcl_snapshot {"hash":"d69290f67f0815d76ae7c7e76df5dcf123683ffe","type":"INDEX","name":"DRM_TTRASLADO_TINVENT_REC","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TTRASLADO_TINVENT_REC</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TTRASLADO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>TRASLADO_TINVENT_REC</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}