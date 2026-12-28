create index wksp_wsdosrm.idx_notif_adjunto_nombre on
    wksp_wsdosrm.drm_tnotificacion (
        notif_adjunto_nombre
    );


-- sqlcl_snapshot {"hash":"8e273717dbf8c0f8c8108b6c88ab43076f72c72c","type":"INDEX","name":"IDX_NOTIF_ADJUNTO_NOMBRE","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_NOTIF_ADJUNTO_NOMBRE</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TNOTIFICACION</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>NOTIF_ADJUNTO_NOMBRE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}